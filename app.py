from flask import Flask, render_template, request, jsonify, session, redirect, url_for
from flask_cors import CORS
import mysql.connector
from mysql.connector import Error
import bcrypt
import json
from datetime import date, datetime, timedelta
from decimal import Decimal
import os

app = Flask(__name__)
app.secret_key = os.environ.get('SECRET_KEY', 'restaurant_secret_key_2025')
CORS(app)

# DB CONFIG
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'unzilaazam',  
    'database': 'restaurant_db',
    'autocommit': False
}

def get_db():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        return conn
    except Error as e:
        print(f"DB connection error: {e}")
        return None

def query(sql, params=None, fetchone=False, commit=False):
    conn = get_db()
    if not conn:
        return None
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute(sql, params or ())
        if commit:
            conn.commit()
            return cursor.rowcount
        if fetchone:
            return cursor.fetchone()
        return cursor.fetchall()
    except Error as e:
        conn.rollback()
        raise e
    finally:
        cursor.close()
        conn.close()

def serial(obj):
    """JSON serialiser for Decimal / date / datetime / timedelta."""
    if isinstance(obj, Decimal):
        return float(obj)
    if isinstance(obj, (date, datetime)):
        return obj.isoformat()
    if isinstance(obj, timedelta):
        total = int(obj.total_seconds())
        h, rem = divmod(total, 3600)
        m, s   = divmod(rem, 60)
        return f"{h:02d}:{m:02d}:{s:02d}"
    raise TypeError(f"Not serialisable: {type(obj)}")

def ok(data=None, **kw):
    return jsonify({'success': True, 'data': data, **kw})

def err(msg, code=400):
    return jsonify({'success': False, 'error': msg}), code

# PAGE ROUTES 
@app.route('/')
def index():
    return render_template('index.html')

@app.route('/login')
def login_page():
    return render_template('login.html')

@app.route('/register')
def register_page():
    return render_template('register.html')

@app.route('/customer')
def customer_dashboard():
    if session.get('role') != 'customer':
        return redirect(url_for('login_page'))
    return render_template('customer.html')

@app.route('/staff')
def staff_dashboard():
    if session.get('role') not in ('staff', 'admin'):
        return redirect(url_for('login_page'))
    return render_template('staff.html')

@app.route('/admin')
def admin_dashboard():
    if session.get('role') != 'admin':
        return redirect(url_for('login_page'))
    return render_template('admin.html')

# AUTH 
@app.route('/api/auth/register', methods=['POST'])
def register():
    d = request.json
    name = d.get('name','').strip()
    email = d.get('email','').strip().lower()
    phone = d.get('phone','').strip()
    password = d.get('password','')
    if not all([name, email, password]):
        return err('Name, email and password are required')
    existing = query('SELECT customer_id FROM Customers WHERE email=%s', (email,), fetchone=True)
    if existing:
        return err('Email already registered')
    pw_hash = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
    query('INSERT INTO Customers (name,email,phone,password_hash) VALUES (%s,%s,%s,%s)',
          (name, email, phone, pw_hash), commit=True)
    row = query('SELECT customer_id,name,email FROM Customers WHERE email=%s', (email,), fetchone=True)
    session['user_id'] = row['customer_id']
    session['name']    = row['name']
    session['role']    = 'customer'
    return ok(row)

@app.route('/api/auth/login', methods=['POST'])
def login():
    d = request.json
    email = d.get('email','').strip().lower()
    password = d.get('password','')
    # Try customer
    row = query('SELECT * FROM Customers WHERE email=%s', (email,), fetchone=True)
    if row and bcrypt.checkpw(password.encode(), row['password_hash'].encode()):
        session['user_id'] = row['customer_id']
        session['name']    = row['name']
        session['role']    = 'customer'
        return ok({'role':'customer','name':row['name'],'id':row['customer_id']})
    # Try staff
    row = query('SELECT * FROM Staff WHERE email=%s', (email,), fetchone=True)
    print("Staff row found:", row)
    if row:
        print("Hash from DB:", row['password_hash'])  # add this
        print("Check result:", bcrypt.checkpw(password.encode(), row['password_hash'].encode()))  # add this
    if row and bcrypt.checkpw(password.encode(), row['password_hash'].encode()):
        session['user_id']       = row['staff_id']
        session['name']          = row['name']
        session['role']          = row['role']
        session['restaurant_id'] = row['restaurant_id']
        return ok({'role':row['role'],'name':row['name'],'id':row['staff_id'],
                   'restaurant_id':row['restaurant_id']})
    return err('Invalid credentials', 401)

@app.route('/api/auth/logout', methods=['POST'])
def logout():
    session.clear()
    return ok()

@app.route('/api/auth/me')
def me():
    if 'user_id' not in session:
        return err('Not logged in', 401)
    return ok({'user_id':session['user_id'],'name':session['name'],
               'role':session['role'],
               'restaurant_id':session.get('restaurant_id')})

# RESTAURANTS
@app.route('/api/restaurants')
def get_restaurants():
    rows = query('SELECT * FROM Restaurants')
    return ok(json.loads(json.dumps(rows, default=serial)))

# TABLES
@app.route('/api/tables/available')
def available_tables():
    restaurant_id = request.args.get('restaurant_id')
    date_str      = request.args.get('date')
    time_str      = request.args.get('time')
    capacity      = request.args.get('capacity', 1)
    if not all([restaurant_id, date_str, time_str]):
        return err('restaurant_id, date, time are required')
    sql = """
        SELECT rt.table_id, rt.table_number, rt.capacity, rt.location
        FROM Restaurant_Tables rt
        WHERE rt.restaurant_id = %s
          AND rt.capacity >= %s
          AND rt.status != 'unavailable'
          AND rt.table_id NOT IN (
              SELECT table_id FROM Reservations
              WHERE reservation_date = %s
                AND status NOT IN ('cancelled','completed','no_show')
                AND ABS(TIMESTAMPDIFF(MINUTE, reservation_time, %s)) < 90
          )
        ORDER BY rt.capacity, rt.location
    """
    rows = query(sql, (restaurant_id, capacity, date_str, time_str))
    return ok(json.loads(json.dumps(rows, default=serial)))

# RESERVATIONS
@app.route('/api/reservations', methods=['POST'])
def make_reservation():
    if session.get('role') != 'customer':
        return err('Login as customer', 401)
    d = request.json
    sql = """INSERT INTO Reservations
             (customer_id,table_id,reservation_date,reservation_time,party_size,status,special_requests)
             VALUES (%s,%s,%s,%s,%s,'pending',%s)"""
    query(sql, (session['user_id'], d['table_id'], d['date'], d['time'],
                d['party_size'], d.get('special_requests','')), commit=True)
    return ok({'message': 'Reservation created'})

@app.route('/api/reservations/mine')
def my_reservations():
    if 'user_id' not in session:
        return err('Not logged in', 401)
    sql = """
        SELECT r.reservation_id, r.reservation_date, r.reservation_time,
               r.party_size, r.status, r.special_requests,
               rt.table_number, rt.capacity, rt.location,
               res.name AS restaurant_name
        FROM Reservations r
        JOIN Restaurant_Tables rt ON r.table_id = rt.table_id
        JOIN Restaurants res ON rt.restaurant_id = res.restaurant_id
        WHERE r.customer_id = %s
        ORDER BY r.reservation_date DESC, r.reservation_time DESC
    """
    rows = query(sql, (session['user_id'],))
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/reservations/<int:rid>/cancel', methods=['POST'])
def cancel_reservation(rid):
    if session.get('role') != 'customer':
        return err('Unauthorized', 401)
    n = query("""UPDATE Reservations SET status='cancelled'
                 WHERE reservation_id=%s AND customer_id=%s
                   AND status NOT IN ('cancelled','completed','no_show')""",
              (rid, session['user_id']), commit=True)
    if n == 0:
        return err('Cannot cancel this reservation')
    return ok({'message': 'Cancelled'})

# Staff: today's reservations
@app.route('/api/reservations/today')
def today_reservations():
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    sql = """
        SELECT r.reservation_id, c.name AS customer_name, c.phone,
               rt.table_number, rt.location,
               TIME_FORMAT(r.reservation_time,'%h:%i %p') AS time_slot,
               r.party_size, UPPER(r.status) AS status,
               COALESCE(NULLIF(r.special_requests,''),'—') AS notes
        FROM Reservations r
        JOIN Customers c ON r.customer_id=c.customer_id
        JOIN Restaurant_Tables rt ON r.table_id=rt.table_id
        WHERE rt.restaurant_id=%s AND r.reservation_date=CURDATE()
        ORDER BY r.reservation_time
    """
    rows = query(sql, (rid,))
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/reservations/<int:rid>/status', methods=['POST'])
def update_reservation_status(rid):
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    new_status = request.json.get('status')
    allowed = ('pending','confirmed','cancelled','completed','no_show')
    if new_status not in allowed:
        return err('Invalid status')
    conn = get_db()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('UpdateReservationStatus',
                        (rid, new_status, session['user_id']))
        conn.commit()
        return ok({'message': 'Updated'})
    except Error as e:
        conn.rollback()
        return err(str(e))
    finally:
        cursor.close()
        conn.close()

# MENU 
@app.route('/api/menu/<int:restaurant_id>')
def get_menu(restaurant_id):
    sql = """
        SELECT mc.item_id, mc.name, mc.description, mc.category,
               rm.price, rm.is_available, rm.restaurant_menu_id
        FROM Restaurant_Menu rm
        JOIN Menu_Catalog mc ON rm.item_id=mc.item_id
        WHERE rm.restaurant_id=%s
        ORDER BY mc.category, mc.name
    """
    rows = query(sql, (restaurant_id,))
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/menu/item/<int:item_id>/toggle', methods=['POST'])
def toggle_item(item_id):
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    query('UPDATE Restaurant_Menu SET is_available=1-is_available WHERE item_id=%s AND restaurant_id=%s',
          (item_id, rid), commit=True)
    return ok({'message': 'Toggled'})

@app.route('/api/menu/item/<int:item_id>/price', methods=['POST'])
def update_price(item_id):
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    price = request.json.get('price')
    query('UPDATE Restaurant_Menu SET price=%s WHERE item_id=%s AND restaurant_id=%s',
          (price, item_id, rid), commit=True)
    return ok({'message': 'Price updated'})

# ORDERS
@app.route('/api/orders', methods=['POST'])
def place_order():
    if 'user_id' not in session:
        return err('Not logged in', 401)
    d = request.json
    conn = get_db()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('PlaceOrder', (
            session['user_id'],
            d.get('reservation_id'),
            d.get('restaurant_id'),
            json.dumps(d['items'])
        ))
        conn.commit()
        result = None
        for r in cursor.stored_results():
            result = r.fetchone()
        return ok(result)
    except Error as e:
        conn.rollback()
        return err(str(e))
    finally:
        cursor.close()
        conn.close()

@app.route('/api/orders/mine')
def my_orders():
    if 'user_id' not in session:
        return err('Not logged in', 401)
    sql = """
        SELECT o.order_id, DATE(o.order_time) AS order_date,
               res.name AS restaurant_name,
               GROUP_CONCAT(CONCAT(mc.name,' x',oi.quantity) SEPARATOR ' | ') AS items,
               ROUND(o.total_amount,2) AS total,
               UPPER(o.status) AS status
        FROM Orders o
        JOIN Restaurants res ON o.restaurant_id=res.restaurant_id
        JOIN Order_Items oi ON o.order_id=oi.order_id
        JOIN Menu_Catalog mc ON oi.item_id=mc.item_id
        WHERE o.customer_id=%s
        GROUP BY o.order_id
        ORDER BY o.order_time DESC
    """
    rows = query(sql, (session['user_id'],))
    return ok(json.loads(json.dumps(rows, default=serial)))

# Staff: all active orders for their restaurant
@app.route('/api/orders/active')
def active_orders():
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    sql = """
        SELECT o.order_id, c.name AS customer_name,
               o.order_time, UPPER(o.status) AS status,
               ROUND(o.total_amount,2) AS total,
               GROUP_CONCAT(CONCAT(mc.name,' x',oi.quantity) SEPARATOR ' | ') AS items,
               r.reservation_id, rt.table_number
        FROM Orders o
        JOIN Customers c ON o.customer_id=c.customer_id
        JOIN Order_Items oi ON o.order_id=oi.order_id
        JOIN Menu_Catalog mc ON oi.item_id=mc.item_id
        LEFT JOIN Reservations r ON o.reservation_id=r.reservation_id
        LEFT JOIN Restaurant_Tables rt ON r.table_id=rt.table_id
        WHERE o.restaurant_id=%s AND o.status NOT IN ('served','cancelled')
        GROUP BY o.order_id
        ORDER BY o.order_time
    """
    rows = query(sql, (rid,))
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/orders/<int:oid>/advance', methods=['POST'])
def advance_order(oid):
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    transitions = {'placed':'preparing','preparing':'served'}
    row = query('SELECT status FROM Orders WHERE order_id=%s', (oid,), fetchone=True)
    if not row:
        return err('Order not found', 404)
    new_status = transitions.get(row['status'])
    if not new_status:
        return err('Cannot advance order from current status')
    query('UPDATE Orders SET status=%s WHERE order_id=%s', (new_status, oid), commit=True)
    return ok({'new_status': new_status})

# REVIEWS 
@app.route('/api/reviews', methods=['POST'])
def post_review():
    if session.get('role') != 'customer':
        return err('Login as customer', 401)
    d = request.json
    query('INSERT INTO Reviews (customer_id,restaurant_id,rating,comment) VALUES (%s,%s,%s,%s)',
          (session['user_id'], d['restaurant_id'], d['rating'], d.get('comment','')), commit=True)
    return ok({'message': 'Review posted'})

@app.route('/api/reviews/<int:restaurant_id>')
def get_reviews(restaurant_id):
    sql = """SELECT rv.rating, rv.comment, rv.review_date, c.name AS customer_name
             FROM Reviews rv JOIN Customers c ON rv.customer_id=c.customer_id
             WHERE rv.restaurant_id=%s ORDER BY rv.review_date DESC LIMIT 20"""
    rows = query(sql, (restaurant_id,))
    return ok(json.loads(json.dumps(rows, default=serial)))

# ADMIN REPORTS
@app.route('/api/admin/report')
def admin_report():
    if session.get('role') != 'admin':
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    conn = get_db()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('GetRestaurantReport', (rid,))
        results = []
        for rs in cursor.stored_results():
            results.append(json.loads(json.dumps(rs.fetchall(), default=serial)))
        return ok(results)
    finally:
        cursor.close()
        conn.close()

@app.route('/api/admin/clv')
def customer_lifetime():
    if session.get('role') != 'admin':
        return err('Unauthorized', 401)
    sql = """
        SELECT c.customer_id, c.name, c.email,
               COALESCE(r_agg.total_reservations,0) AS total_reservations,
               COALESCE(o_agg.total_orders,0) AS total_orders,
               COALESCE(o_agg.lifetime_spend,0.00) AS lifetime_spend,
               COALESCE(r_agg.last_visit,'Never') AS last_visit
        FROM Customers c
        LEFT JOIN (
            SELECT customer_id, COUNT(*) AS total_reservations, MAX(reservation_date) AS last_visit
            FROM Reservations GROUP BY customer_id
        ) r_agg ON c.customer_id=r_agg.customer_id
        LEFT JOIN (
            SELECT customer_id, COUNT(*) AS total_orders, ROUND(SUM(total_amount),2) AS lifetime_spend
            FROM Orders GROUP BY customer_id
        ) o_agg ON c.customer_id=o_agg.customer_id
        ORDER BY lifetime_spend DESC
    """
    rows = query(sql)
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/admin/daily-revenue')
def daily_revenue():
    if session.get('role') != 'admin':
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    sql = """SELECT DATE(order_time) AS order_date,
                    COUNT(order_id) AS total_orders,
                    ROUND(SUM(total_amount),2) AS daily_revenue
             FROM Orders WHERE restaurant_id=%s
             GROUP BY DATE(order_time) ORDER BY order_date DESC LIMIT 14"""
    rows = query(sql, (rid,))
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/admin/table-util')
def table_utilisation():
    if session.get('role') != 'admin':
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    sql = """SELECT rt.table_number, rt.capacity, rt.location,
                    COUNT(r.reservation_id) AS total_reservations
             FROM Restaurant_Tables rt
             LEFT JOIN Reservations r ON rt.table_id=r.table_id
             WHERE rt.restaurant_id=%s
             GROUP BY rt.table_id ORDER BY rt.table_number"""
    rows = query(sql, (rid,))
    return ok(json.loads(json.dumps(rows, default=serial)))

@app.route('/api/admin/ratings')
def ratings():
    sql = """SELECT rest.name,
                    ROUND(AVG(rv.rating),1) AS avg_rating,
                    COUNT(rv.review_id) AS review_count,
                    CASE WHEN AVG(rv.rating)>=4.5 THEN 'Excellent'
                         WHEN AVG(rv.rating)>=3.5 THEN 'Good'
                         WHEN AVG(rv.rating)>=2.5 THEN 'Average'
                         ELSE 'Needs Improvement' END AS rating_label
             FROM Restaurants rest
             LEFT JOIN Reviews rv ON rest.restaurant_id=rv.restaurant_id
             GROUP BY rest.restaurant_id"""
    rows = query(sql)
    return ok(json.loads(json.dumps(rows, default=serial)))

# Staff: menu performance
@app.route('/api/staff/menu-performance')
def menu_performance():
    if session.get('role') not in ('staff','admin'):
        return err('Unauthorized', 401)
    rid = session.get('restaurant_id')
    sql = """SELECT mc.name, mc.category, rm.price,
                    SUM(oi.quantity) AS total_sold,
                    ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue
             FROM Menu_Catalog mc
             JOIN Restaurant_Menu rm ON mc.item_id=rm.item_id AND rm.restaurant_id=%s
             JOIN Order_Items oi ON mc.item_id=oi.item_id
             JOIN Orders o ON oi.order_id=o.order_id
             WHERE o.status!='cancelled' AND o.restaurant_id=%s
             GROUP BY mc.item_id HAVING total_sold>0 ORDER BY total_sold DESC"""
    rows = query(sql, (rid, rid))
    return ok(json.loads(json.dumps(rows, default=serial)))

if __name__ == '__main__':
    app.run(debug=True, port=5000)
