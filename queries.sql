-- Project: Event_hive

-- Query-1

--question:
-- Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. 
-- Include cancelled bookings and order by booking ID from lowest to highest.
-- Required columns: booking_id, attendee_name, event_id, event_title, tickets_booked, total_price, status
-- Use INNER JOIN across all three tables.

-- ans:
select 
b.id as booking_id,
u.name as attendee_name,
e.id as event_id,
e.title as event_title,
b.tickets_booked as tickets_booked,
b.total_price as total_price,
b.status as status

from bookings as b
inner join users as u on u.id = b.attendee_id
inner join events as e on e.id = b.event_id
order by b.id asc;


-- query - 2 

-- question: 
-- Find events that have never received a booking. An event with only cancelled bookings still has booking history.
-- Return the event ID, title, and category in ascending event ID order. Required columns: event_id, title, category ,
-- Use NOT EXISTS.

-- answer: 
select
e.id as event_id,
e.title as title,
e.category as category
from events as e
where not exists (
    select  b.id 
    from bookings as b
    where b.event_id = e.id
)
order by e.id asc;


-- query - 3 


--question: 
-- Find events in the tech category that have at least one available seat and 
-- start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06). Use this fixed cutoff even if you run the query on another day. Return the event ID, title, available seats, and price. 
-- Sort by start time, then event ID, both ascending.
-- Required columns: event_id, title, available_seats, price
-- Use WHERE, AND, and ORDER BY.

-- answer:
select
e.id as event_id,
e.title as title,
e.available_seats as available_seats,
e.price as price
from events as e
where e.category = 'tech'
and e.available_seats > 0
and e.date >= timestamptz '2027-02-01 09:00:00+06'
order by e.date asc, e.id asc;

-- query - 4 

-- question: 
-- Report only events with more than two confirmed bookings. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Show the highest revenue first. 
-- If two events have the same revenue, show the smaller event ID first.
-- Required columns: event_id, title, confirmed_bookings, tickets_sold, revenue Use WHERE, GROUP BY, HAVING, COUNT, and SUM.

-- answer:
select
e.id as event_id,
e.title as title,
count(b.id) as confirmed_bookings,
sum(b.tickets_booked) as tickets_sold,
sum(b.total_price) as revenue
from events as e
inner join bookings as b on b.event_id = e.id
where b.status = 'confirmed'
group by e.id, e.title
having count(b.id) > 2
order by revenue desc, e.id asc;


