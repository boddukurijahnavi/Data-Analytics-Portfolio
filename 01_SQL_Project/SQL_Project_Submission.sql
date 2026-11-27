-- -----------------------------------------------------------------------SQL CAPSTONE PROJECT -----------------------------------------------------------------------
-- This project revolves around an E-commerce Platform and is divided into logical phases, escalating from basic setup to advanced database administration.

-- Phase 1: Database Setup & Basic Commands
-- Goal: Test table creation, constraints, and basic data insertion.

-- 1. Schema Design: Create a database named EcomDB. Inside it, create three tables: customers, products, and orders.
--    a. Ensure customers has a unique email.
--    b. products needs a price and stock_quantity.
--    c. orders must link to customers (Foreign Key) and record the order_date.
create database EcomDB;
use EcomDB;

create table customers(
	customer_id INT PRIMARY KEY,
    cust_name varchar(50) not null,
    mobile_no varchar(10),
    email_id varchar(90) unique
    );
    
create table products(
	product_id int primary key,
    prod_name varchar(50) not null,
    price int,
    category varchar(50),
    stock_quantity int
    );

create table orders(
	ordr_id int primary key,
    customer_id int,
    product_id int,
    quantity int,
    order_date date
    );

-- 2. Data Insertion: Insert at least 5 customers, 5 products, and 8 orders (ensure some customers have multiple orders).
Insert into customers values
(1,'Joseph','8787878787','abc@gmail.com'),
(2,'Vijay','9898989898','xyz@yahoo.com'),
(3,'kiran',null,'ghi@gmail.com'),
(4,'Riya','6786876767','mno@yahoo.com'),
(5,'Jyothi',null,'stu@mail.com');

INSERT INTO products VALUES 
(101, 'Laptop',50000,'Electronics', 10),
(102, 'T-Shirt',1000,'Apparel',80),
(103, 'Phone',30000,'Electronics',5),
(104, 'Jeans',2500,'Apparel', 0),
(105, 'Desk Lamp',1500,'Furniture',12),
(106, 'Headphones',4000,'Electronics', 25);

Insert into Orders values
(201,2,103,2,'2026-02-21'),
(202,1,102,10,'2026-04-27'),
(203,2,105,1,'2025-06-07'),
(204,4,103,6,'2026-01-21'),
(205,3,105,3,'2025-07-05'),
(206,4,106,2,'2025-12-31'),
(207,5,101,1,'2024-09-26'),
(208,2,103,4,'2026-03-11'),
(209,4,104,8,'2026-05-04');

-- Basic Queries:
-- 1. Write a query to fetch all orders made by a specific customer.
select * from orders where customer_id=4;

-- 2. Write an update statement to change the stock_quantity of a product after an order is placed.
Insert into orders values(210,1,102,3,'2026-06-29');
update products set stock_quantity = stock_quantity-3 where product_id=(select product_id from orders where ordr_id=210);
update products set stock_quantity= stock_quantity- (select quantity from orders where ordr_id= 210) where product_id=(select product_id from orders where ordr_id=210);

-- 3. Delete a product that has never been ordered (using a subquery).
Insert into products values(107,'Pen',20,'Stationery',20);
delete from products where not product_id in (select product_id from orders);
-- set sql_safe_updates=0;

-- Phase 2: Intermediate Queries & Aggregations
-- Goal: Test Joins, Group By, and Subqueries.

-- 1.The Comprehensive Invoice:Write a query that joins customers,orders,and products to display a clean invoice:Order_ID,Customer_Name,Product_Name,Quantity_Ordered,and Total_Price.
select o.ordr_id 'Order_ID',c.cust_name 'Customer_Name',p.prod_name 'Product_Name', o.quantity 'Quantity_ordered',o.quantity * p.price 'Total_Price'
from orders o
join customers c on o.customer_id=c.customer_id
join products p on o.product_id=p.product_id;

-- 2. Customer Spending: Find the total amount spent by each customer. Display the customer's name and their total spending, sorted from highest to lowest.
select c.cust_name 'Customer_Name',sum(p.price*o.quantity) 'Total_Spending' from customers c 
join orders o on o.customer_id=c.customer_id
join products p on o.product_id=p.product_id
 group by c.cust_name order by Total_Spending desc; 

-- 3. Top Selling Product: Write a query to find which product has sold the highest total quantity.
select p.prod_name,sum(o.quantity) 'ordered_qty' FROM orders o join products p on p.product_id=o.product_id group by p.product_id order by ordered_qty desc limit 1;

-- 4. Subqueries/Filtering: Find all customers who have spent more than the average spending of all customers combined.
select c.cust_name 'Customer_Name',sum(p.price*o.quantity) 'Total_Spending' 
from customers c 
join orders o on o.customer_id=c.customer_id
join products p on o.product_id=p.product_id
group by c.cust_name,c.customer_id 
having sum(p.price*o.quantity) > (select AVg(Total_Spending) from ( select sum(p.price*o.quantity) 'Total_Spending' from orders o join products p 
 on o.product_id=p.product_id group by o.customer_id) as Average_Spending); 


-- Phase 3: Advanced Concepts (Window Functions & Indexing)
-- Goal: Test analytical functions and performance optimization.
-- 1. Window Functions (DENSE_RANK / RANK): *
--   a. Rank the products within each category based on their price (descending). Ask them to explain the difference between RANK() and DENSE_RANK() during their submission.
select category,price, RANK() over (partition by category order by price desc) as rank_num from products;

-- 2. Running Totals: For a specific customer, list all their orders with the order_date, the order_amount, and a running total of their spending using window functions.
select o.order_date,(o.quantity*p.price) 'order_amount', sum(o.quantity*p.price) over(order by o.order_date) as Running_total from orders o 
join products p on o.product_id=p.product_id where o.customer_id=2 order by o.order_date;

-- 3. Indexing for Performance: * Analyze the orders table for performance bottlenecks (e.g., frequent searches based on order_date).
-- a. Create an index on the order_date column and explain why indexing speeds up retrieval.
create index performance on orders(order_date);
show index from orders;


-- Phase 4: Programmability (Stored Procedures & Triggers)
-- Goal: Test business logic automation and safe transaction handling.
-- 1. Automated Audit Trail (Trigger): Create an order_audit table. Write a trigger that automatically logs a new entry into this audit table whenever a new order
-- is inserted (capturing order_id, action_time, and an action message).
CREATE TABLE order_audit (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action_type VARCHAR(20),     
    order_id INT,
    action_message VARCHAR(255),
    action_time DATETIME
);

DELIMITER //
create trigger Automated_Audit_trail 
after insert on orders
for each row
begin
	Insert into order_audit (action_type,order_id,action_message,action_time)
    values('INSERT',new.ordr_id,'New order placed',now());
end //
DELIMITER ;

-- Testing the trigger
Insert into orders values(212,4,101,2,'2026-06-30');
select * from orders;
select * from order_audit;


-- 2. Inventory Checkout (Stored Procedure): Write a Stored Procedure named PlaceOrder that takes p_customer_id, p_product_id, and p_quantity as inputs.
--   a. Inside the procedure, check if the stock_quantity is sufficient.
--   b. If yes, insert the order, reduce the product stock, and COMMIT.
--   c. If stock is insufficient, ROLLBACK the transaction and throw an error.
DELIMITER //
create procedure PlaceOrder(IN p_ordr_id int,IN p_customer_id int,in p_product_id int,in p_quantity int)
begin
	declare stock int;
    select stock_quantity into stock from products where product_id=p_product_id;
	if stock>p_quantity then
	insert into orders(ordr_id,customer_id,product_id,quantity,order_date) values(p_ordr_id,p_customer_id,p_product_id,p_quantity,now());
    update products set stock_quantity=stock_quantity-p_quantity where product_id=p_product_id;
    commit;
    Else
    rollback; 
    signal sqlstate '45000' set message_text='Insufficient stock';
    end if;
end //
DELIMITER ;
   
call PlaceOrder(245,3,105,2); 
call PlaceOrder(213,3,104,2); 
 
-- Phase 5: Security & User Permissions
-- Goal: Test database administration fundamentals.

-- 1. Create a new MySQL user named junior_analyst@localhost.
create user 'junior_analyst'@'localhost' identified by 'pwd456789';
select Host,user from mysql.user;

-- 2. Grant this user SELECT (read-only) permissions on the products and customers tables, but no permission to alter or delete data.
Grant select on ecomdb.customers to 'junior_analyst'@'localhost';
Grant select on ecomdb.products to 'junior_analyst'@'localhost';
show grants for 'junior_analyst'@'localhost';

-- 3. Revoke the SELECT permission on the customers table to test that your security restrictions are working.
revoke select on ecomdb.customers from 'junior_analyst'@'localhost';
show grants for 'junior_analyst'@'localhost';
--------------------------------------------------- ALL THE BEST ---------------------------------------------------------------------------------------------------
---------------------------------------------------- THANK YOU --------------------------------------------------------------------------------------------------
