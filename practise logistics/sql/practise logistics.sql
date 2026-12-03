create database practise;
use practise;
select distinct
delivery_time_hours
from practise_logistics
limit 15;
create table practise_logistics(
delivery_id decimal(7, 2),
delivery_partner varchar(50),
package_type varchar(50),
vehicle_type varchar(50),
delivery_mode varchar(50),
region varchar(20),
weather_condition varchar(50),
distance_km decimal(7, 2),
package_weight_kg decimal(7, 2),
delivery_time_hours varchar(50),
expected_time_hours	varchar(50),
`delayed` varchar(20),
delivery_status varchar(50),
delivery_rating int,
delivery_cost decimal (7, 2)
);

create or replace view practise_logistics_analytics as
select
row_number () over () as rn,
delivery_id,
delivery_partner,
package_type,
vehicle_type,
delivery_mode,
region,
weather_condition,
distance_km,
case 
when distance_km < 75 then '0-75 km'
when distance_km < 150 then '75-150 km'
when distance_km < 225 then '150-225 km'
else '225+ km'
end as distance_bucket,
package_weight_kg,
cast(right(delivery_time_hours, 2) as unsigned) as actual_hours,
cast(right(expected_time_hours, 2) as unsigned) as expected_hours,
cast(right(delivery_time_hours, 2) as signed)
-cast(right(expected_time_hours, 2) as signed) as hour_variance,
case when `delayed`='yes' then 1 else 0 end as is_delayed,
case when delivery_status='failed' then 1 else 0 end as is_failed,
delivery_rating,
delivery_cost
from practise_logistics;

select
weather_condition,
count(*)as shipments,
round(100.0*avg(is_delayed), 2) as delay_rate,
round(100.0*avg(is_failed), 2) as failed_rate,
round(avg(actual_hours), 2) as avg_actual_hours,
round(avg(delivery_rating)) as avg_rating
from practise_logistics_analytics
group by weather_condition
order by delay_rate desc;

select
delivery_partner,
count(*)as shipments,
round(100.0*avg(is_delayed), 2) as delay_rate,
round(100.0*avg(is_failed), 2) as failed_rate,
round(avg(delivery_cost)) as avg_cost,
round(avg(delivery_rating)) as avg_rating
from practise_logistics_analytics
group by delivery_partner
order by delay_rate desc;

select
delivery_mode,
count(*) as shipments,
round(100.0*avg(is_delayed), 2) as delay_rate,
round(100.0*avg(is_failed), 2) as failed_rate,
round(avg(actual_hours), 2) as avg_actual_hours,
round(avg(expected_hours), 2)as avg_expected_hours,
round(avg(delivery_rating))as avg_rating,
round(sum(case when is_delayed='yes'then 1 else 0 end))as delay_total_cost
from practise_logistics_analytics
group by delivery_mode
order by delay_rate;

select*from practise_logistics_analytics;



