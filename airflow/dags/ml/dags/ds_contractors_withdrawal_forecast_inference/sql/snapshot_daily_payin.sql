{% from 'vars.jinja' import database, warehouse_, schema, role %}

{% set database = database | default("placeholder") %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set schema = schema | default("placeholder") %}
{% set role = role | default("placeholder") %}

use role {{ role }};

use warehouse {{ warehouse_ }};

create table if not exists {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payin_snapshot as
select
    *,
    date_trunc('day', saved_at) as snapshot_saved_date
from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payin
where 2 = 1;

merge into {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payin_snapshot as dps
using (
    select
        *,
        date_trunc('day', saved_at) as snapshot_saved_date

    from {{ database }}.{{ schema }}.ic_forecast_model_output_daily_payin
) as dp on dp.ic_payin_forecast_id = dps.ic_payin_forecast_id and dp.snapshot_saved_date = dps.snapshot_saved_date
when matched then
    update set
        dps.ic_payin_forecast_id = dps.ic_payin_forecast_id,
        dps.agg_type = dp.agg_type,
        dps.agg_column = dp.agg_column,
        dps.forecast_day = dp.forecast_day,
        dps.is_eom_peak_heuristic = dp.is_eom_peak_heuristic,
        dps.payment_cycle_scale = dp.payment_cycle_scale,
        dps.contract_type = dp.contract_type,
        dps.forecast_type = dp.forecast_type,
        dps.train_start_date = dp.train_start_date,
        dps.train_end_date = dp.train_end_date,
        dps.batch_forecast_start_date = dp.batch_forecast_start_date,
        dps.batch_forecast_end_date = dp.batch_forecast_end_date,
        dps.forecast_usd = dp.forecast_usd,
        dps.count_contract_due_next_day = dp.count_contract_due_next_day,
        dps.average_pay_in_previous_month = dp.average_pay_in_previous_month,
        dps.ratio_contracts_inactive = dp.ratio_contracts_inactive,
        dps.average_correction_ratio_previous_month = dp.average_correction_ratio_previous_month,
        dps.saved_at = dp.saved_at,
        dps.snapshot_saved_date = dp.snapshot_saved_date
when not matched then insert
    (
        ic_payin_forecast_id,
        agg_type,
        agg_column,
        forecast_day,
        is_eom_peak_heuristic,
        payment_cycle_scale,
        contract_type,
        forecast_type,
        train_start_date,
        train_end_date,
        batch_forecast_start_date,
        batch_forecast_end_date,
        forecast_usd,
        count_contract_due_next_day,
        average_pay_in_previous_month,
        ratio_contracts_inactive,
        average_correction_ratio_previous_month,
        saved_at,
        snapshot_saved_date
    )
values
(
        dp.ic_payin_forecast_id,
        dp.agg_type,
        dp.agg_column,
        dp.forecast_day,
        dp.is_eom_peak_heuristic,
        dp.payment_cycle_scale,
        dp.contract_type,
        dp.forecast_type,
        dp.train_start_date,
        dp.train_end_date,
        dp.batch_forecast_start_date,
        dp.batch_forecast_end_date,
        dp.forecast_usd,
        dp.count_contract_due_next_day,
        dp.average_pay_in_previous_month,
        dp.ratio_contracts_inactive,
        dp.average_correction_ratio_previous_month,
        dp.saved_at,
        dp.snapshot_saved_date
);