/* sample data standing in for the four xlsx workbooks */
data saletable;
input order_id customer_id product_id sales profit;
datalines;
1 1 1 250 40
2 2 2 120 -10
3 1 3 480 95
4 3 1 300 60
5 4 2 90 15
6 2 3 610 120
7 5 1 150 25
8 3 2 220 30
;
run;
data cust;
length customer_name $12 province $14;
input id customer_name $ province $;
datalines;
1 Alice Ontario
2 Bob Quebec
3 Carla Alberta
4 Dmitri Ontario
5 Elena Quebec
;
run;
data prod;
length product_name $12;
input id product_name $;
datalines;
1 Desk
2 Chair
3 Lamp
;
run;
data returntable;
input order_id;
datalines;
2
5
8
6
;
run;

proc sql;/*merges the tables into one*/
create table Newone as 
select s.*,c.*,p.*
from saletable as s left join cust as c
on s.customer_id=c.id 
left join
prod as p on s.product_id=p.id;
quit;

/*shows the highest sales from customers*/
proc sql;
create table highs as
select customer_name as customers, sum(profit) as profit format=dollar18.
from Newone
group by customer_name
order by profit desc;
quit;

* region distribution;
proc sql;
create table prosale as 
select province, sum(Sales) as sale format=dollar18.
from NewOne
group by province
;quit;
* region proportion;
proc sql;
create table propct as
select province, sale, sale/sum(sale) as pct
from prosale
;quit;

/*highest product return*/
proc sql;
create table returnProd as
select r.*,n.product_name 
from returntable as r
left join NewOne as n
on r.order_id=n.order_id
;quit;

proc sql;
create table groupreturn as
select product_name, count(*) as returns
from returnProd
group by product_name
order by returns descending
;quit;

