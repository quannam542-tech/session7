create schema kha2;
set search_path to kha2;
CREATE TABLE customer (
                          customer_id SERIAL PRIMARY KEY,
                          full_name VARCHAR(100),
                          email VARCHAR(100),
                          phone VARCHAR(15)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customer(customer_id),
                        total_amount DECIMAL(10,2),
                        order_date DATE
);
-- Chèn khách hàng
INSERT INTO customer (full_name, email, phone)
VALUES
    ('Nguyễn Văn A', 'a.nguyen@example.com', '0901234567'),
    ('Trần Thị B', 'b.tran@example.com', '0912345678'),
    ('Lê Văn C', 'c.le@example.com', '0923456789');


INSERT INTO orders (customer_id, total_amount, order_date)
VALUES
    (1, 250000.00, '2025-12-01'),
    (2, 150000.50, '2025-12-03'),
    (1, 320000.75, '2025-12-05');

INSERT INTO orders (customer_id, total_amount, order_date)
VALUES
    (2, 180000.00, '2025-10-15'),
    (3, 220000.00, '2025-10-20');


INSERT INTO orders (customer_id, total_amount, order_date)
VALUES
    (1, 200000.00, '2025-11-05'),
    (3, 300000.00, '2025-11-18');
--1
create view v_order_summary as
    select o.total_amount,c.full_name,o.order_date
        from orders o join customer c on o.customer_id = c.customer_id
        ;

--2
select * from v_order_summary;
--3
create view v_order_summary
as
select o.total_amount,o.order_date
from orders o
        WITH CHECK OPTION
;

update v_order_summary
SET total_amount = 300000.00
WHERE order_date = '2025-12-01';
--4

create MATERIALIZED view V_doanhthumoithang
as
select  DATE_TRUNC('month', o.order_date) as "tháng",sum(o.total_amount)
from orders o
group by  DATE_TRUNC('month', o.order_date);


--5
drop view v_order_summary;
drop MATERIALIZED view V_doanhthumoithang;
