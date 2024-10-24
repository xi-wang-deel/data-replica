{% from 'vars.jinja' import database, warehouse_, schema, role %}

{% set database = database | default("placeholder") %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set schema = schema | default("placeholder") %}
{% set role = role | default("placeholder") %}

use role {{ role }};

use warehouse {{ warehouse_ }};

create table if not exists {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout_snapshot as
select
    *,
    date_trunc('day', saved_at) as snapshot_saved_date
from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout
where 2 = 1;

merge into {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout_snapshot as dps
using (
    select
        *,
        date_trunc('day', saved_at) as snapshot_saved_date

    from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payout
) as dp on dp.ic_payout_forecast_id = dps.ic_payout_forecast_id and dp.snapshot_saved_date = dps.snapshot_saved_date
when matched then
    update set
        dps.ic_payout_forecast_id = dps.ic_payout_forecast_id,
        dps.agg_type = dp.agg_type,
        dps.agg_column = dp.agg_column,
        dps.forecast_day = dp.forecast_day,
        dps.one_day_forecast_usd = dp.one_day_forecast_usd,
        dps.three_day_forecast_usd = dp.three_day_forecast_usd,
        dps.one_day_actual_usd = dp.one_day_actual_usd,
        dps.three_day_actual_usd = dp.three_day_actual_usd,
        dps.saved_at = dp.saved_at,
        dps.snapshot_saved_date = dp.snapshot_saved_date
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
        saved_at,
        snapshot_saved_date
    )
values
(
    dp.ic_payout_forecast_id,
    dp.agg_type,
    dp.agg_column,
    dp.forecast_day,
    dp.one_day_forecast_usd,
    dp.three_day_forecast_usd,
    dp.one_day_actual_usd,
    dp.three_day_actual_usd,
    dp.saved_at,
    dp.snapshot_saved_date
);
