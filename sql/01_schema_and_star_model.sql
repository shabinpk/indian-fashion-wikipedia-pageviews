CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE raw.wiki_fashion_pageviews (
    brand_name     TEXT,
    article_title  TEXT,
    segment        TEXT,
    market_scope   TEXT,
    access_type    TEXT,
    view_date      DATE,
    views          INTEGER
);

select * from raw.wiki_fashion_pageviews;


create table analytics.dim_access as
select row_number() over(order by access_type) as access_id,access_type from
(select distinct access_type from raw.wiki_fashion_pageviews)
a; 
alter table analytics.dim_access add primary key (access_id);

select * from analytics.dim_access;


create table analytics.dim_brand as
select row_number() over(order by market_scope,segment,brand_name) as brand_id,brand_name,article_title,segment,market_scope 
from (select distinct brand_name, article_title,segment,market_scope from raw.wiki_fashion_pageviews) b;
alter table analytics.dim_brand add primary key(brand_id);
select * from analytics.dim_brand;

create table analytics.dim_dates as
select d::date as view_date,extract(year from d)::int as year,
extract(quarter from d)::int as quarter,extract(month from d)::int as month_num,
to_char(d,'Month')as month_name,extract(day from d)::int as day_of_month,
to_char(d,'Dy')as day_name,case when extract(isodow from d) in (6,7) then true else false end as is_weekend
from generate_series((select min(view_date)from raw.wiki_fashion_pageviews),(select max(view_date)from raw.wiki_fashion_pageviews),interval '1 day') d;
alter table analytics.dim_dates add primary key(view_date);
select * from analytics.dim_dates;

create table analytics.fact_pageviews as 
select r.view_date,b.brand_id,a.access_id,r.views
from  raw. wiki_fashion_pageviews r join analytics.dim_brand b on r.brand_name=b.brand_name
join analytics.dim_access a on r.access_type=a.access_type;
alter table analytics.fact_pageviews
add constraint fk_date foreign key(view_date)references analytics.dim_dates(view_date),
add constraint fk_brand foreign key(brand_id) references analytics.dim_brand(brand_id),
add constraint fk_access foreign key(access_id) references analytics.dim_access(access_id);
select * from analytics.fact_pageviews;