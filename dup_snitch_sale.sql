##cleaning data

### create duplicate table
use snitch;
create table dup_snitch_sale like snitch;

insert dup_snitch_sale
select * from snitch;

### check duplicate data

select *, 
row_number() over(partition by Order_ID, Customer_Name, Product_Name, Order_Date) as row_num
from dup_snitch_sale;

with dup_cte as
(select *, 
row_number() over(partition by Order_ID, Customer_Name, Product_Name, Order_Date) as row_num
from dup_snitch_sale)
select * from dup_cte 
where row_num > 1;

##standadize data
### trim string
select Customer_Name, trim(Customer_Name) from dup_snitch_sale;

update dup_snitch_sale
set Customer_Name = trim(Customer_Name),
	Product_Category = trim(Product_Category),
	Product_Name = trim(Product_Name),
    City = trim(City),
    Segment = trim(Segment);
    
### ckeck typo in category and name
select distinct Product_Category from dup_snitch_sale
order by 1;

select distinct Product_Name from dup_snitch_sale
order by 1;

select distinct City from dup_snitch_sale
order by 1;

select distinct City, concat(upper(left(City,1)),lower(substring(City,2)))
from dup_snitch_sale;

update dup_snitch_sale
set City = concat(upper(left(City,1)),lower(substring(City,2)));

select distinct City,
case 
	when City = 'Bangalore' then 'Bengaluru'
	when City in ('Hyd', 'Hyderbad') then 'Hyderabad'
    end
from dup_snitch_sale
where City in ('Bangalore', 'Hyd', 'Hyderbad');

update dup_snitch_sale
set City = 
case 
	when City = 'Bangalore' then 'Bengaluru'
	when City in ('Hyd', 'Hyderbad') then 'Hyderabad'
    end
where City in ('Bangalore', 'Hyd', 'Hyderbad');

select distinct Segment from dup_snitch_sale
order by 1;

select * from dup_snitch_sale
where Segment = ''
order by 1;
### This column is not importance so we can let column be the same

###correctd date 

select Order_Date,
case when Order_Date like '%-%-%' and substring(Order_Date,5,1) = '-' then str_to_date(Order_Date, '%Y-%m-%d')
	when Order_Date like '%-%-%' and substring(Order_Date,3,1) = '-' then str_to_date(Order_Date, '%d-%m-%Y')
    when Order_Date like '%/%/%' and substring(Order_Date,5,1) = '/' then str_to_date(Order_Date, '%Y/%m/%d')
    end as Re_date from dup_snitch_sale;
    
    update dup_snitch_sale
    set Order_Date =
    case when Order_Date like '%-%-%' and substring(Order_Date,5,1) = '-' then str_to_date(Order_Date, '%Y-%m-%d')
	when Order_Date like '%-%-%' and substring(Order_Date,3,1) = '-' then str_to_date(Order_Date, '%d-%m-%Y')
    when Order_Date like '%/%/%' and substring(Order_Date,5,1) = '/' then str_to_date(Order_Date, '%Y/%m/%d')
    end;
    
    
select Order_Date from dup_snitch_sale;
    
alter table dup_snitch_sale
modify column Order_Date date; 

select * from dup_snitch_sale
where Units_Sold = ''; 

select * from dup_snitch_sale
where Units_Sold = ''
	and Sales_Amount = 0;
    
update dup_snitch_sale
set Units_sold = 0
where Units_sold = '';

select * from dup_snitch_sale;

alter table dup_snitch_sale
add column Revenue decimal(10,2);

alter table dup_snitch_sale
add column Is_return boolean default false;

update dup_snitch_sale
set Is_return = true
where Units_sold < 0;

select * from dup_snitch_sale
where Unit_Price = 0
	or Unit_Price < 0;
    
update dup_snitch_sale
set Unit_Price = null
where Unit_Price = '';

update dup_snitch_sale
set `Discount_%` = null
where `Discount_%` = '';

##column revenue is not include discount more than 100% if discount ismore than 100% then it is null
##revenue less than 0 is return product
select Product_Name, Sales_Amount, round((Units_Sold*(Unit_Price-(Unit_Price*`Discount_%`))),2) as revenue
from dup_snitch_sale
where `Discount_%` < 1 or `Discount_%` = 0;

update dup_snitch_sale
set Revenue = round((Units_Sold*(Unit_Price-(Unit_Price*`Discount_%`))),2)
where `Discount_%` < 1 or `Discount_%` = 0;

select * from dup_snitch_sale
where Revenue < 0;

alter table dup_snitch_sale
modify column Units_Sold int;

alter table dup_snitch_sale
modify column Unit_Price decimal(10,2);

alter table dup_snitch_sale
modify column `Discount_%` decimal(5,2);

alter table dup_snitch_sale
modify column Sales_Amount decimal(10,2);



