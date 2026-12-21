# EventHive — Event Management & Ticket Booking Database


## Project Overview

EventHive is a PostgreSQL database project designed for managing community events and ticket bookings. It stores information about users, events, and bookings while maintaining accurate ticket availability and booking history.

The database supports practical reporting requirements, such as identifying events that have never received a booking, finding available tech events, tracking confirmed ticket sales, and calculating event revenue.

This project demonstrates relational database design, entity relationships, primary keys, foreign keys, database constraints, and four essential SQL query techniques: `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, and `HAVING`.

---

## Design Considerations

- The database consists of three tables: `users`, `events`, and `bookings`.
- A user can have either an `attendee` or an `organizer` role. The default role is `attendee`.
- An organizer can create and manage multiple events, while each event belongs to exactly one organizer.
- A user can make multiple bookings, and an event can receive multiple bookings.
- The `bookings` table connects users and events, representing the many-to-many (M:N) attendance relationship.
- An organizer can also book tickets, but cannot book tickets for their own events.
- Event titles are not unique because different events can share the same title.
- Each event must have a positive total seat capacity.
- Available seats must remain between zero and the event's total capacity.
- Ticket prices cannot be negative and are stored with two decimal places using `NUMERIC(10,2)`.
- Each booking must reserve at least one ticket.
- A booking starts with the `confirmed` status and can later become `cancelled`.
- Confirmed bookings reduce available seats, while cancelled bookings restore the reserved seats.
- Cancelled bookings remain in the database to preserve booking history.
- The booking's `total_price` stores the original ticket cost at the time of booking. Later changes to an event's ticket price do not affect previous bookings.
- Every table contains automatically populated `created_at` and `updated_at` timestamps.
- The `updated_at` timestamp is refreshed whenever a row changes.
- SQL queries use table aliases and uppercase SQL keywords for readability and consistency.

---

## Database Tables

### 1. Users Table

Stores the information of all EventHive users, including attendees and organizers.

**Attributes:**

- `id` — Primary Key (automatically generated).
- `name` — User's full name (required).
- `email` — User's email address (unique and required).
- `password` — Hashed password (required).
- `role` — User role (`attendee` or `organizer`), default is `attendee`.
- `created_at` — Timestamp when the account was created.
- `updated_at` — Timestamp of the most recent update.

### 2. Events Table

Stores information about events created and managed by organizers.

**Attributes:**

- `id` — Primary Key (automatically generated).
- `title` — Event title (required, not unique).
- `description` — Event description (required).
- `category` — Event category (required).
- `date` — Event date and time (required).
- `location` — Event location (required).
- `total_seats` — Total event capacity (must be greater than zero).
- `available_seats` — Currently available seats (between zero and total capacity; initially equal to `total_seats`).
- `price` — Price per ticket (zero or greater, stored with two decimal places).
- `organizer_id` — Foreign Key referencing `users(id)`.
- `created_at` — Timestamp when the event was created.
- `updated_at` — Timestamp of the most recent update.

### 3. Bookings Table

Stores ticket booking records and connects users with events.

**Attributes:**

- `id` — Primary Key (automatically generated).
- `event_id` — Foreign Key referencing `events(id)`.
- `attendee_id` — Foreign Key referencing `users(id)`.
- `tickets_booked` — Number of tickets reserved (must be at least one).
- `total_price` — Original total booking amount at the time of booking.
- `status` — Booking status (`confirmed` or `cancelled`), default is `confirmed`.
- `created_at` — Timestamp when the booking was created.
- `updated_at` — Timestamp of the most recent update.

---

## Table Relationships

The database contains three main one-to-many (1:N) relationships.

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events | 1:N | N:1 | An organizer can create zero or more events. Each event belongs to one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking belongs to one event. |

### Many-to-Many (M:N) Relationship: Users ↔ Events

A user can book multiple events, and an event can have multiple users attending it.

This M:N relationship is implemented through the `bookings` table, which acts as a junction table between `users` and `events`.

The organizer relationship is separate from the attendance relationship.

---

## Entity Relationship Diagram (ERD)

The ERD illustrates the three database tables, their attributes, primary keys, foreign keys, constraints, and relationships.

**ERD Link:** [View EventHive Database ERD](https://drive.google.com/file/d/1XneVqCCEAzinzGdp52SZef7OME8x-M6q/view)

---

## queries.sql Explanation

The `queries.sql` file contains four PostgreSQL queries written according to the assignment requirements. Each query is labelled with a comment and uses the required SQL concepts.

### Query 1: Booking History — INNER JOIN

**Requirement:**

Return every booking with the attendee's name, event ID, event title, number of tickets booked, original booking total, and booking status.

**Explanation:**

The `bookings` table is joined with the `users` table using `attendee_id` and with the `events` table using `event_id`.

Both relationships use `INNER JOIN` to retrieve matching records from all three tables.

The query includes both confirmed and cancelled bookings because the assignment requires complete booking history.

The results are ordered by booking ID in ascending order.

### Query 2: Events with No Booking History — NOT EXISTS

**Requirement:**

Find events that have never received any booking.

**Explanation:**

The query uses `NOT EXISTS` with a correlated subquery to check whether a booking record exists for each event.

An event is returned only when no matching booking exists in the `bookings` table.

An event with only cancelled bookings is not included because cancelled bookings still count as booking history.

The results are ordered by event ID in ascending order.

### Query 3: Available Tech Events — WHERE

**Requirement:**

Find tech events that have available seats and start on or after 1 February 2027 at 09:00 in Dhaka (`2027-02-01 09:00:00+06`).

**Explanation:**

The query uses the `WHERE` clause to filter events based on three conditions:

1. The event category must be `tech`.
2. The event must have at least one available seat.
3. The event date must be on or after `2027-02-01 09:00:00+06`.

The conditions are combined using the `AND` operator.

The fixed date and time ensure that the query produces consistent results regardless of when it is executed.

The results are ordered by event date and then event ID, both in ascending order.

### Query 4: Ticket Sales and Revenue — GROUP BY and HAVING

**Requirement:**

Report events with more than two confirmed bookings, including their confirmed booking count, total tickets sold, and total revenue.

**Explanation:**

The query uses the `WHERE` clause to exclude cancelled bookings before performing any grouping.

`GROUP BY` groups the booking records by event ID and event title. Grouping by event ID ensures that different events with the same title remain separate.

The aggregate functions calculate the required results:

- `COUNT()` counts the confirmed bookings for each event.
- `SUM()` calculates the total number of tickets sold.
- Another `SUM()` calculates the total revenue from confirmed bookings.

The `HAVING` clause filters grouped results and keeps only events with more than two confirmed bookings.

Finally, the results are ordered by revenue in descending order, followed by event ID in ascending order when revenues are equal.

---

## Key Features

- Three-table relational database design.
- Proper implementation of primary keys and foreign keys.
- One-to-many and many-to-many relationships.
- Role-based user classification using CHECK constraints.
- Unique email addresses and required fields.
- Seat capacity and ticket price validation.
- Confirmed and cancelled booking management.
- Restoration of available seats when a booking is cancelled.
- Preservation of historical booking prices.
- Automatic creation and update timestamps.
- Four PostgreSQL queries using:
  - `INNER JOIN`
  - `NOT EXISTS`
  - `WHERE`
  - `GROUP BY`
  - `HAVING`
  - `COUNT()`
  - `SUM()`
  - `ORDER BY`

---

## Viva Video

Four viva questions to be answered in English. Each answer must be between **2 and 4 minutes**, with the face visible throughout the recording.

**Video Submission Links:**

1. **Primary Keys:** https://youtu.be/yXkpnKh5pP0?si=kibNlkQaISv1cpBQ
2. **Foreign Keys:** https://youtu.be/bQ9WHidhlyI?si=p1eAzH4HOddT0jvf
3. **WHERE vs HAVING:** https://youtu.be/paWYHO2XaBM?si=TldsJQ-lUmjqr0tO
4. **INNER JOIN vs LEFT JOIN:** https://youtu.be/a0HNb8i296Y?si=5GZYAqki5jJzIP69
**Topics Covered:**

1. **Primary Keys** — Properties and importance in identifying rows.
2. **Foreign Keys** — Maintaining valid relationships between tables.
3. **WHERE vs HAVING** — Filtering individual rows and grouped results.
4. **INNER JOIN vs LEFT JOIN** — Understanding matching and non-matching records.

---

## Conclusion

EventHive demonstrates how a relational database can be designed to manage events and ticket bookings while maintaining data integrity and accurate business records.

Through three interconnected tables, appropriate constraints, and four practical PostgreSQL queries, the project addresses event management, booking history, ticket availability, and revenue reporting.

It also demonstrates how database relationships and business rules directly influence the accuracy and reliability of query results.

---

**Technology Used:** PostgreSQL, draw.io
**Project:** EventHive — Database Design & SQL Queries  
