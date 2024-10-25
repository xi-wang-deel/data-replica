{% from 'vars.jinja' import database, warehouse_, schema, role %}

{% set database = database | default("placeholder") %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set schema = schema | default("placeholder") %}
{% set role = role | default("placeholder") %}

use role {{ role }};

use warehouse {{ warehouse_ }};

create table if not exists {{ database }}.{{ schema }}.ic_forecast_model_output_monthly_payout_snapshot as
select
    *,
    date_trunc('day', saved_at) as snapshot_saved_date
from {{ database }}.{{ schema }}.ic_forecast_model_output_monthly_payout
where 2 = 1;

merge into {{ database }}.{{ schema }}.ic_forecast_model_output_monthly_payout_snapshot as dps
using (
    select
        *,
        date_trunc('day', saved_at) as snapshot_saved_date

    from {{ database }}.{{ schema }}.ic_forecast_model_output_monthly_payout
) as dp on dp.agg_type = dps.agg_type and dp.agg_column=dps.agg_column and dp.forecast_month=dps.forecast_month and dp.snapshot_saved_date = dps.snapshot_saved_date
when matched then
    update set
        dps.agg_type=dps.agg_type,
        dps.agg_column=dps.agg_column,
        dps.forecast_month=dps.forecast_month,
        dps.sum_one_day_forecast_usd=dps.sum_one_day_forecast_usd,
        dps.sum_one_day_actual_usd=dps.sum_one_day_actual_usd,
        dps.sum_one_day_absolute_error_usd=dps.sum_one_day_absolute_error_usd,
        dps.pct_mean_one_day_absolute_percentual_error=dps.pct_mean_one_day_absolute_percentual_error,
        dps.pct_min_one_day_percentual_error=dps.pct_min_one_day_percentual_error,
        dps.pct_p05_one_day_percentual_error=dps.pct_p05_one_day_percentual_error,
        dps.pct_p10_one_day_percentual_error=dps.pct_p10_one_day_percentual_error,
        dps.min_one_day_error_usd=dps.min_one_day_error_usd,
        dps.p05_one_day_error_usd=dps.p05_one_day_error_usd,
        dps.p10_one_day_error_usd=dps.p10_one_day_error_usd,
        dps.sum_three_day_forecast_usd=dps.sum_three_day_forecast_usd,
        dps.sum_three_day_actual_usd=dps.sum_three_day_actual_usd,
        dps.sum_three_day_absolute_error_usd=dps.sum_three_day_absolute_error_usd,
        dps.pct_mean_three_day_absolute_percentual_error=dps.pct_mean_three_day_absolute_percentual_error,
        dps.pct_min_three_day_percentual_error=dps.pct_min_three_day_percentual_error,
        dps.pct_p05_three_day_percentual_error=dps.pct_p05_three_day_percentual_error,
        dps.pct_p10_three_day_percentual_error=dps.pct_p10_three_day_percentual_error,
        dps.min_three_day_error_usd=dps.min_three_day_error_usd,
        dps.p05_three_day_error_usd=dps.p05_three_day_error_usd,
        dps.p10_three_day_error_usd=dps.p10_three_day_error_usd,
        dps.last_month_min_one_day_error_usd=dps.last_month_min_one_day_error_usd,
        dps.pct_last_month_min_one_day_percentual_error=dps.pct_last_month_min_one_day_percentual_error,
        dps.last_month_min_three_day_error_usd=dps.last_month_min_three_day_error_usd,
        dps.pct_last_month_min_three_day_percentual_error=dps.pct_last_month_min_three_day_percentual_error,
        dps.last_three_months_min_one_day_error_usd=dps.last_three_months_min_one_day_error_usd,
        dps.pct_last_three_months_min_one_day_percentual_error=dps.pct_last_three_months_min_one_day_percentual_error,
        dps.last_three_months_min_three_day_error_usd=dps.last_three_months_min_three_day_error_usd,
        dps.pct_last_three_months_min_three_day_percentual_error=dps.pct_last_three_months_min_three_day_percentual_error,
        dps.saved_at=dps.saved_at,
        dps.snapshot_saved_date=dps.snapshot_saved_date
when not matched then insert
    (
        agg_type,
        agg_column,
        forecast_month,
        sum_one_day_forecast_usd,
        sum_one_day_actual_usd,
        sum_one_day_absolute_error_usd,
        pct_mean_one_day_absolute_percentual_error,
        pct_min_one_day_percentual_error,
        pct_p05_one_day_percentual_error,
        pct_p10_one_day_percentual_error,
        min_one_day_error_usd,
        p05_one_day_error_usd,
        p10_one_day_error_usd,
        sum_three_day_forecast_usd,
        sum_three_day_actual_usd,
        sum_three_day_absolute_error_usd,
        pct_mean_three_day_absolute_percentual_error,
        pct_min_three_day_percentual_error,
        pct_p05_three_day_percentual_error,
        pct_p10_three_day_percentual_error,
        min_three_day_error_usd,
        p05_three_day_error_usd,
        p10_three_day_error_usd,
        last_month_min_one_day_error_usd,
        pct_last_month_min_one_day_percentual_error,
        last_month_min_three_day_error_usd,
        pct_last_month_min_three_day_percentual_error,
        last_three_months_min_one_day_error_usd,
        pct_last_three_months_min_one_day_percentual_error,
        last_three_months_min_three_day_error_usd,
        pct_last_three_months_min_three_day_percentual_error,
        saved_at,
        snapshot_saved_date
    )
values
(
    dp.agg_type,
    dp.agg_column,
    dp.forecast_month,
    dp.sum_one_day_forecast_usd,
    dp.sum_one_day_actual_usd,
    dp.sum_one_day_absolute_error_usd,
    dp.pct_mean_one_day_absolute_percentual_error,
    dp.pct_min_one_day_percentual_error,
    dp.pct_p05_one_day_percentual_error,
    dp.pct_p10_one_day_percentual_error,
    dp.min_one_day_error_usd,
    dp.p05_one_day_error_usd,
    dp.p10_one_day_error_usd,
    dp.sum_three_day_forecast_usd,
    dp.sum_three_day_actual_usd,
    dp.sum_three_day_absolute_error_usd,
    dp.pct_mean_three_day_absolute_percentual_error,
    dp.pct_min_three_day_percentual_error,
    dp.pct_p05_three_day_percentual_error,
    dp.pct_p10_three_day_percentual_error,
    dp.min_three_day_error_usd,
    dp.p05_three_day_error_usd,
    dp.p10_three_day_error_usd,
    dp.last_month_min_one_day_error_usd,
    dp.pct_last_month_min_one_day_percentual_error,
    dp.last_month_min_three_day_error_usd,
    dp.pct_last_month_min_three_day_percentual_error,
    dp.last_three_months_min_one_day_error_usd,
    dp.pct_last_three_months_min_one_day_percentual_error,
    dp.last_three_months_min_three_day_error_usd,
    dp.pct_last_three_months_min_three_day_percentual_error,
    dp.saved_at,
    dp.snapshot_saved_date
);