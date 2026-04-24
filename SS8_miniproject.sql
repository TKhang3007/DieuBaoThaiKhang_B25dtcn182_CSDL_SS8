create database ss8_miniproject;
use ss8_miniproject;

drop database ss8_miniproject;
-- tao bang
create table customer (
    customer_id varchar(10) primary key,
    full_name varchar(100),
    email varchar(100) unique,
    gender varchar(10),
    birth_date date
);

create table category (
    category_id varchar(10) primary key,
    category_name varchar(100)
);

create table product (
    product_id varchar(10) primary key,
    product_name varchar(100),
    price float,
    category_id varchar(10),
    foreign key (category_id) references category(category_id)
);

create table orders (
    order_id varchar(10) primary key,
    customer_id varchar(10),
    order_date date,
    foreign key (customer_id) references customer(customer_id)
);

create table order_detail (
    order_id varchar(10),
    product_id varchar(10),
    quantity int,
    price float,
    primary key (order_id, product_id),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references product(product_id)
);

-- Them du lieu
insert into customer
values
('c01','Nguyen Van A','a@gmail.com','nam','2000-01-01'),
('c02','Tran Thi B','b@gmail.com','nu','2002-02-02'),
('c03','Nguyen Van C','c@gmail.com','nam','2004-02-02'),
('c04','Le Van D','d@gmail.com','nam','2007-02-02');

insert into category
values
('cat01','dien tu'),
('cat02','thoi trang'),
('cat03','gia dung');

insert into product
values
('p01','dien thoai',1000,'cat01'),
('p02','laptop',1500,'cat01'),
('p03','tai nghe',300,'cat01'),
('p04','ao so mi',200,'cat02'),
('p05','quan jean',400,'cat02'),
('p06','noi com',500,'cat03');

insert into orders
values
('o01','c01','2025-01-01'),
('o02','c02','2025-01-02'),
('o03','c01','2025-01-03'),
('o04','c03','2025-01-04');

insert into order_detail
values
('o01','p01',2,1000),
('o01','p04',1,200),
('o02','p02',1,1500),
('o02','p05',2,400),
('o03','p03',3,300),
('o04','p06',1,500);

-- Cap nhat san pham:
update product
set price = 1200
where product_id = 'p01';

update customer
set email = 'new@gmail.com'
where customer_id = 'c01';

-- Xoa du leu
delete from order_detail
where order_id = 'o01'
	and product_id = 'p01';

-- Truy van du lieu:
-- 1.
select full_name, email,
case 
    when gender = 'nam' then 'nam'
    else 'nu'
end as gioi_tinh
from customer;

-- 2. top 3 khach hang tre nhat
select full_name,
year(now()) - year(birth_date) as age
from customer
order by age asc
limit 3;

-- 3. Hien thi don hang + ten khach hang
select o.order_id, c.full_name
from orders o
inner join customer c 
on o.customer_id = c.customer_id;

-- 4. dem san pham theo danh muc (>=2)
select category_id, count(*) as total_product
from product
group by category_id
having count(*) >= 2;

-- 5. San pham co gia > trung binh
select *
from product
where price > (select avg(price)
from product);

-- 6. khach hang chua tung dat hang
select *
from customer
where customer_id not in (
    select customer_id from orders
);

-- 7. danh muc co doanh thu > 120% trung binh
select p.category_id, sum(od.quantity * od.price) as revenue
from order_detail od
join product p on od.product_id = p.product_id
group by p.category_id
having sum(od.quantity * od.price) > (
    select avg(total_revenue) * 1.2
    from (
        select sum(od2.quantity * od2.price) as total_revenue
        from order_detail od2
        join product p2 on od2.product_id = p2.product_id
        group by p2.category_id
    ) as temp
);

-- 8. san pham dat nhat tung danh muc
select *
from product p
where price = (
    select max(price)
    from product
    where category_id = p.category_id
);

-- 9. khach hang vip mua dien tu
select full_name
from customer
where customer_id in (
    select customer_id
    from orders
    where order_id in (
        select order_id
        from order_detail
        where product_id in (
            select product_id
            from product
            where category_id = (
                select category_id
                from category
                where category_name = 'dien tu'
            )
        )
    )
);