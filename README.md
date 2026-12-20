# EventHive — Database Design & SQL Queries

## Project Overview
EventHive is a PostgreSQL database project for an event booking platform.
It stores users, events and bookings, and answers practical questions such as which events were never booked, which tech events still have seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with four core SQL query types: joins, existence checks, filtering and grouping.

## Design Considerations
- The database has three tables: `users`, `events` and `bookings`.
- A user can book the same event more than once, and an event can be booked by many users.
- Role and booking status use `CHECK` constraints, so the allowed values are easy to change later.
- A booking keeps its `total_price` as it was at booking time. A later price change does not change old bookings.
- `available_seats` always stays between 0 and `total_seats`.
- A cancelled booking stays in the booking history and is excluded from ticket sales and revenue.
- Event titles are not unique, because different events can share a title.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at`. `created_at` fills in automatically, and `updated_at` is refreshed by a trigger whenever a row changes.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

## Database Tables

### Users Table
- `id` (Primary Key, SERIAL)
- `name` (required)
- `email` (unique, required)
- `password` (required, hashed)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

### Events Table
- `id` (Primary Key, SERIAL)
- `title` (required, not unique)
- `description` (required)
- `category` (required)
- `date` (TIMESTAMPTZ, required)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at`, `updated_at`

### Bookings Table
- `id` (Primary Key, SERIAL)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (1 or more)
- `total_price` (0 or more, fixed at booking time)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|---|---|---|
| User → Events (organizes) | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings (makes) | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings (receives) | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The `bookings` table sits in the middle and holds the extra data such as tickets, price and status. |

## ERD
[EventHive ERD](https://dbdiagram.io/d/6b27ccbca0e1079a3aa13bf9)

## queries.sql Explanation
All four queries are in `queries.sql`, in order, and each one is labelled with a comment.

### Query 1: Booking history (INNER JOIN)
**Requirement:** Show every booking with the attendee name and event title, ordered by booking ID.

**Explanation:** `bookings` is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`. Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost. Cancelled bookings also appear, and `ORDER BY` booking ID gives the required order.

### Query 2: Events with no booking history (NOT EXISTS)
**Requirement:** Find events that have never received a booking.

**Explanation:** For each event, the inner `SELECT` looks for any row in `bookings` that points to it. `NOT EXISTS` keeps the event only when that search finds nothing. An event whose only bookings are cancelled still has history, so it is not listed.

### Query 3: Available tech events (WHERE, AND, ORDER BY)
**Requirement:** List tech events with at least one available seat that start on or after 1 February 2027 at 09:00 (Dhaka time).

**Explanation:** Three conditions are joined with `AND`: the category is `tech`, `available_seats` is above 0, and the date is on or after `2027-02-01 09:00:00+06` (the cutoff time itself is included). The result is sorted by start time, then by event ID.

### Query 4: Ticket sales and revenue (GROUP BY, HAVING, COUNT, SUM)
**Requirement:** Report events with more than two confirmed bookings, showing confirmed bookings, tickets sold and revenue.

**Explanation:** `WHERE` removes cancelled bookings before grouping, because `WHERE` filters rows. `GROUP BY` event ID makes one group per event, which keeps two events with the same title separate. `HAVING COUNT(...) > 2` then removes small groups, because `HAVING` filters groups after `COUNT` and `SUM` are calculated. The result is sorted by revenue (highest first), then by event ID.

## Key Features
- Clean three-table design with proper keys and constraints
- Booking price snapshot stored at booking time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the provided sample dataset (5 users, 7 events, 15 bookings)

## Files
- `README.md`: project explanation
- `queries.sql`: the four SQL queries
- `schema.sql`: table creation SQL

## Viva Video
[Viva video link](https://drive.google.com/file/d/1P8r3VYTQRwnMG-_nswPjMAogXbd0WfJ_/view?usp=sharing)

## Conclusion
EventHive shows how an event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.