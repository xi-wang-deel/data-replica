{% from 'vars.jinja' import database, warehouse_, schema, role %}

{% set database = database | default("placeholder") %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set schema = schema | default("placeholder") %}
{% set role = role | default("placeholder") %}

use role {{ role }};

use warehouse {{ warehouse_ }};

create table if not exists {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout as
select
    *
from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout_snapshot
qualify row_number() over (partition by ic_payout_forecast_id order by saved_at desc) = 1;

merge into {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout as dp
using (
    select
        *

    from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout_snapshot
    where saved_at >= (select max(saved_at) from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout_snapshot)
) as dps on dp.ic_payout_forecast_id = dps.ic_payout_forecast_id
when matched then
    update set
        dp.ic_payout_forecast_id = dps.ic_payout_forecast_id,
        dp.agg_type = dps.agg_type,
        dp.agg_column = dps.agg_column,
        dp.forecast_day = dps.forecast_day,
        dp.one_day_forecast_usd = dps.one_day_forecast_usd,
        dp.three_day_forecast_usd = dps.three_day_forecast_usd,
        dp.one_day_actual_usd = dps.one_day_actual_usd,
        dp.three_day_actual_usd = dps.three_day_actual_usd,
        dp.saved_at = dps.saved_at
when not matched then insert
    (
        ic_payout_forecast_id,
        agg_type,
        agg_column,
        forecast_day,
        one_day_forecast_usd,
        three_day_forecast_usd,
        one_day_actual_usd,
        three_day_actual_usd,
        saved_at
    )
values
(
    dps.ic_payout_forecast_id,
    dps.agg_type,
    dps.agg_column,
    dps.forecast_day,
    dps.one_day_forecast_usd,
    dps.three_day_forecast_usd,
    dps.one_day_actual_usd,
    dps.three_day_actual_usd,
    dps.saved_at
);
