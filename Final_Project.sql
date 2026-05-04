create database Final_Project;
use Final_Project

--Displaying All The Data In The Tables
select *from sales.staffs
select *from sales.stores
select *from sales.customers
select *from sales.order_items
select *from sales.orders
select *from production.brands
select *from production.categories
select *from production.products
select *from production.stocks

--Questions
--1)Which bike is most expensive? What could be the motive behind pricing this bike at the high price?

select top 1 max(i.list_price) as max_list_price , p.product_name , b.brand_name
from production.products p
inner join sales.order_items i 
on p.product_id=i.item_id
inner join production.brands b
on p.brand_id=b.brand_id
group by p.product_id, p.product_name , b.brand_name
order by max_list_price desc

--2)How many total customers does BikeStore have? Would you consider people with order status 3 as customers substantiate your answer?

select count (customer_id) #Customers
from sales.customers

select count(customer_id) #Customers, order_status
from sales.orders
group by order_status
having order_status !=3
order by order_status

--3)How many stores does BikeStore have?

select count(distinct store_id) as #Stores
from sales.stores

--4)What is the total price spent per order? Hint: total price = [list_price] *[quantity]*(1-[discount])

select I.order_id, max(I.list_price) Price_Per_Order, sum(I.list_price*quantity*(1-discount)) As Total_price
from sales.order_items I
group by order_id

--5)What’s the sales/revenue per store? Hint: Sales revenue = ([list_price] *[quantity]*(1-[discount]))

select store_id , sum(I.list_price*I.quantity*(1-I.discount)) As Sales_revenue
from sales.orders O inner join sales.order_items I
on O.order_id=I.order_id
group by store_id
order by store_id Asc

--6)Which category is most sold?

select top 1 c.category_name ,count(quantity) As quantity
from production.products p
inner join sales.order_items S
on p.product_id=S.product_id
inner join production.categories C
on p.category_id=C.category_id
group by c.category_name
order by quantity desc

--7)Which category rejected more orders?

select c.category_name 
from production.products P
inner join sales.order_items S
on p.product_id=S.product_id
inner join production.categories C
on p.category_id=C.category_id
where S.order_id in(
	  select top 1 count(R.order_status) n
	  from sales.orders R inner join sales.order_items I
	  on R.order_id=I.order_id
	  where R.order_status=3
	  order by n desc)
group by c.category_name


--8)Which bike is the least sold?

select sum(S.quantity) quantity , P.product_name
from sales.order_items S inner join production.products P
on S.product_id=P.product_id
group by product_name
having sum(S.quantity)=1
order by quantity asc

--9)What’s the full name of a customer with ID 259?

select concat(s.first_name,' ',s.last_name) full_name
from sales.customers S
where s.customer_id = 259

--10)What did the customer on question 9 buy and when? What’s the status of this order?

select concat(C.first_name,' ',C.last_name) full_name, O.order_date, O.order_status , P.product_name
from sales.orders O 
inner join sales.customers C
on C.customer_id=O.customer_id
inner join sales.order_items I
on O.order_id=I.order_id
inner join production.products P
on p.product_id=I.product_id
where C.customer_id=259
group by  O.order_date, O.order_status , P.product_name , first_name, last_name

--11)Which staff processed the order of customer 259? And from which store?

select concat(C.first_name,' ',C.last_name) full_name_customer, P.product_name, concat(S.first_name,' ',S.last_name) full_name_staff, ST.store_name
from sales.orders O 
inner join sales.customers C
on C.customer_id=O.customer_id
inner join sales.staffs S
on O.staff_id=S.staff_id
inner join sales.order_items I
on O.order_id=I.order_id
inner join production.products P
on p.product_id=I.product_id
inner join sales.stores st
on O.store_id=ST.store_id
where C.customer_id=259
group by  P.product_name , C.first_name, C.last_name, S.first_name, S.last_name, ST.store_name

--12)How many staff does BikeStore have? Who seems to be the lead Staff at BikeStore?

select count(S.staff_id) #Staff
from sales.staffs S

select count(S.staff_id) #Staff ,concat(S.first_name,' ',S.last_name) Lead_Staff_name
from sales.staffs S
where S.manager_id is NULL
group by S.first_name, S.last_name

--13)Which brand is the most liked?

select top 1 sum(quantity) Quantity, brand_name
from production.brands B 
inner join production.products P
on B.brand_id=P.brand_id
inner join sales.order_items I
on P.product_id=I.product_id
group by brand_name
order by Quantity desc

--14)How many categories does BikeStore have, and which one is the least liked?

select count(category_id) #category
from production.categories

select top 1 C.category_id, C.category_name , sum(quantity) quantity
from production.categories C 
inner join production.products P
on C.category_id=P.category_id
inner join sales.order_items I
on P.product_id=I.product_id
group by C.category_id, C.category_name
order by quantity asc

--15)Which store still have more products of the most liked brand?

select top 1 sum(I.quantity) Quantity_Ordered, sum(St.quantity) Quantity_Stock, B.brand_name , s.store_name
from sales.order_items I
inner join production.stocks St
on I.product_id=St.product_id
inner join production.products P
on I.product_id=P.product_id
inner join Production.brands B
on B.brand_id=P.brand_id
inner join sales.stores S
on st.store_id=s.store_id
where B.brand_name='Electra'
group by B.brand_name, S.store_name
order by Quantity_Stock desc

select top 1 sum(I.quantity) Quantity_Ordered, sum(St.quantity) Quantity_Stock, B.brand_name , s.store_name
from sales.order_items I
inner join production.stocks St
on I.product_id=St.product_id
inner join production.products P
on I.product_id=P.product_id
inner join Production.brands B
on B.brand_id=P.brand_id
inner join sales.stores S
on st.store_id=s.store_id
where brand_name in(
		select top 1 brand_name
		from production.brands B 
		inner join production.products P
		on B.brand_id=P.brand_id
		inner join sales.order_items I
		on P.product_id=I.product_id
		group by brand_name
		order by sum(I.quantity) desc)
group by B.brand_name, S.store_name
order by Quantity_Stock desc

--16)Which state is doing better in terms of sales?

select top 1 sum(I.list_price*quantity*(1-discount)) As Total_price, C.state
from sales.orders O
inner join sales.order_items I
on O.order_id=I.order_id
inner join sales.customers C
on O.customer_id=C.customer_id
group by C.state
order by Total_price desc

--17)What’s the discounted price of product id 259?

select sum(list_price*(discount)) Discounted_Price , product_id
from sales.order_items
where product_id=259
group by product_id

--18)What’s the product name, quantity, price, category, model year and brand name of product number 44?

select p.product_name,
	   sum(I.quantity) Quantity,
	   sum(I.list_price*quantity*(1-discount)) As Total_price,
	   c.category_name,
	   p.model_year,
	   B.brand_name
from sales.order_items I
inner join production.products P
on I.product_id=P.product_id
inner join production.brands B
on p.brand_id=B.brand_id
inner join production.categories C
on C.category_id=P.category_id
where p.product_id=44
group by p.product_name, c.category_name, p.model_year, B.brand_name

--19)What’s the zip code of CA?

select zip_code
from sales.customers
where state='CA'

--20)How many states does BikeStore operate in?

select count(distinct c.state) #States
from sales.customers c

--21)How many bikes under the children category were sold in the last 8 months?

select sum(I.quantity) Quantity
from sales.orders O
inner join sales.order_items I
on O.order_id=I.order_id
inner join production.products P
on p.product_id=I.product_id
inner join production.categories C
on C.category_id=P.category_id
where c.category_name='Children Bicycles' 
	  and O.shipped_date >= dateadd(MONTH,-8,(select max(order_date) from sales.orders))

--22)What’s the shipped date for the order from customer 523

select shipped_date
from sales.orders
where customer_id=523

--23)How many orders are still pending?

select count(O.order_id) #order_Still_pending
from sales.orders O
where O.order_status=1

--24)What’s the names of category and brand does "Electra white water 3i - 2018" fall under?

select B.brand_name, C.category_name
from production.products P
inner join production.brands B
on P.brand_id=B.brand_id
inner join production.categories C
on P.category_id=C.category_id
where p.product_name='Electra white water 3i - 2018'