-- test with the slack ids of Monika Pavlova and Martin Wanjiru
with base as (
    select
        'U06R38CLCP7' as slack_user_id,
        'Monika Pavlova' as name

    union all

    select
        'U0665F70PL0' as slack_user_id,
        'Martin Wanjiru' as name

    union all

    select
        'U0665F70PL0' as slack_user_id,
        'Martin Wanjiru' as name
)

select
    'awesome people' as name,
    array_agg(distinct slack_user_id) within group (order by slack_user_id) as slack_user_id
from base

union all
select
    'Monika Pavlova' as name,
    array_agg('U06R38CLCP7') as slack_user_id
