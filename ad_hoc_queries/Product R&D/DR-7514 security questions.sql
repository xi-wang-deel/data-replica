-- How many monthly Change password we have?

select to_char(RESETTED_AT, 'YYYY-MM'), count(distinct USER_ID), count(1)
from TRANSFORMATION.DEEL_PUBLIC.USER_SNAPSHOT
group by 1
order by 1 desc
;


-- How many monthly change payment method/ add new payment method we have exclude bank account?
select to_char(UPDATED_AT, 'YYYY-MM'), count(distinct METHOD_ID), count(1)
from TRANSFORMATION.DEEL_PUBLIC.DEEL_PAYMENT_METHODS_SNAPSHOT
where PAYMENT_METHOD != 'bank_transfer'
group by 1
order by 1 desc;

-- How many monthly MFA replacement request we have?
select * from TRANSFORMATION.DEEL_PUBLIC.USER_SNAPSHOT;

-- How many monthly login attempt without cookie?
-- How many monthly phone change? Email change?
with inp as (
    select distinct USER_ID, EMAIL, lead(EMAIL) over(partition by USER_ID order by DBT_VALID_FROM) next_em, to_char(DBT_VALID_FROM, 'YYYY-MM') DBT_VALID_FROM_mth
    from TRANSFORMATION.DEEL_PUBLIC.USER_SNAPSHOT
    order by DBT_VALID_FROM_mth asc
)
select DBT_VALID_FROM_mth, count(1)
from inp
where email <> next_em
and EMAIL is not null and next_em is not null
group by 1;

with inp as (
    select USER_ID, count(distinct EMAIL) cnt
    from TRANSFORMATION.DEEL_PUBLIC.USER_SNAPSHOT
    group by 1
)
select cnt, count(1) from inp group by 1 order by 1;
select * from inp where cnt = 105
order by USER_ID

-- How is the division of our users between - contractors , employers, employees ? in absolute numbers
