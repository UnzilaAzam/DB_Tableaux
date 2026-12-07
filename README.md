# Tableaux - Multi-Restaurant Reservation & Ordering System

A full-stack web application for managing **table reservations, menus, orders and reviews** across **two restaurants** from a single platform. Built with **Flask** and **MySQL**, with separate dashboards for customers, restaurant staff and admins.

---

## Features

### Customer
- Register and log in securely (bcrypt-hashed passwords)
- Browse restaurants and their individual menus and prices
- Search available tables by restaurant, date, time and party size
- Make, view and cancel reservations
- Place orders, either linked to a reservation or as a walk-in
- Leave ratings and reviews for a restaurant

### Staff (scoped to their own restaurant)
- View today's reservations and confirm, complete, cancel or mark no-shows
- See live active orders and advance them (`placed → preparing → served`)
- Toggle menu item availability and update prices
- View menu performance (units sold and revenue)

### Admin (scoped to their own restaurant)
- Reservation counts by status, revenue summary and top-selling items
- Daily revenue for the last 14 days
- Table utilisation report
- Customer lifetime value (CLV) report
- Restaurant ratings overview

---

## The Two Restaurants

The system is **multi-tenant**: every staff member belongs to one restaurant, and all staff and admin data is automatically filtered to that restaurant. Customers are shared across both.

| | **Aurora Bay** | **Ember District** |
|---|---|---|
| Restaurant ID | `1` | `2` |
| Hours | 12:00 – 23:00 | 12:00 – 23:00 |
| Tables | 8 (6 indoor × 4 seats, 2 outdoor × 6 seats) | 9 (1 bar × 2, 6 indoor × 4, 2 outdoor × 6) |
| Signature dishes | Lemon Herb Calamari, Seafood Risotto, Tropical Fruit Tart | Spicy Loaded Fries, Smoky BBQ Beef Ribs, Dark Chocolate Brownie |
| Staff | 1 admin + 3 staff | 1 admin + 3 staff |

Both restaurants share a common **menu catalog**, and each sets its own **price and availability** per item through the `Restaurant_Menu` table. Each also has its own signature items.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Backend | Python, Flask, Flask-CORS |
| Database | MySQL 8.0.16+ (views, triggers, stored procedures) |
| Authentication | Session-based, bcrypt password hashing |
| Frontend | HTML templates (Jinja2) with JavaScript `fetch` calls to the REST API |

---

## Project Structure

```
restaurant-reservation-system/
|--- README.md
|--- database/
│   |--- script1.sql        # Schema: tables, constraints, indexes
│   |--- script2.sql        # Views, triggers, stored procedures
│   |--- script3.sql        # Sample data for both restaurants
│   |___ script4.sql        # Example queries (note: contains UPDATE/DELETE)
|___ Tableaux/
    |--- app.py             # Flask app and REST API
    |--- requirements.txt
    |--- hash.py            # Helper to generate bcrypt hashes
    |___ templates/
        |--- base.html
        |--- index.html
        |--- login.html
        |--- register.html
        |--- customer.html
        |--- staff.html
        |___ admin.html
```

---
