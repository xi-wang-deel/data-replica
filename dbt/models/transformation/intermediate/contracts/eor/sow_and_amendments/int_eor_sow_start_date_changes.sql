-- int_eor_sow_start_date_changes.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with window_cte as (

    select
        sow.dbt_scd_id as unique_key,
        sow.dbt_updated_at,
        sow.eor_sow_id,
        sow.eor_contract_id,
        c.eor_signed_ea_at as deel_countersign_ea_at,
        lag(sow.start_date) over (partition by sow.eor_contract_id order by sow.created_at, sow.dbt_updated_at) as previous_start_date,
        sow.start_date,
        lag(sow.late_start_date) over (partition by sow.eor_contract_id order by sow.created_at, sow.dbt_updated_at) as previous_late_start_date,
        sow.late_start_date,
        lag(strip_null_value(sow.data:startDatePushedAt))
            over (partition by sow.eor_contract_id order by sow.created_at, sow.dbt_updated_at)
            as previous_start_date_pushed_at,
        strip_null_value(sow.data:startDatePushedAt) as start_date_pushed_at,
        coalesce(coalesce(previous_start_date_pushed_at, '2100-01-01') != start_date_pushed_at, false) as is_start_date_pushed_at_changed,
        coalesce(coalesce(previous_late_start_date, '2100-01-01') != sow.late_start_date, false) as is_late_start_date_changed,
        sow.created_at
    from {{ ref('eor_sow_snapshot') }} as sow
        inner join {{ ref('int_eor_contracts') }} as c -- Inner join to remove test contracts
            on sow.eor_contract_id = c.eor_contract_id
    qualify
        is_start_date_pushed_at_changed
        or is_late_start_date_changed
        or previous_start_date != sow.start_date -- Don't coalesce previous_start_date; We only want actual changes here
),

reason_cte as (

    select

        -- Primary Key
        unique_key,

        -- IDs
        eor_sow_id,
        eor_contract_id,

        -- Strings
        case
            when is_start_date_pushed_at_changed then 'Country Validation - Same month payment required'
            when deel_countersign_ea_at < start_date and is_late_start_date_changed then 'Country Validation - Needed more EA Signing Lead Time'
            when is_late_start_date_changed then 'EA countersignature after original start date'
            when is_start_date_pushed_at_changed = false and is_late_start_date_changed = false then 'Client Request / Amendment'
        end as start_date_change_reason,

        -- Timestamps
        iff(is_start_date_pushed_at_changed, start_date_pushed_at, dbt_updated_at) as start_date_pushed_at_final,
        iff(is_late_start_date_changed, late_start_date, start_date) as new_start_date,
        coalesce(
            lag(new_start_date) over (partition by eor_contract_id order by start_date_pushed_at_final),
            -- If snapshot is the first for the SOW, take value from a previous SOW (if it exists)
            greatest_ignore_nulls(previous_start_date, previous_late_start_date)
        ) as previous_start_date

    from window_cte


),

final as (

    select

        -- Primary Key
        unique_key,

        -- IDs
        eor_sow_id,
        eor_contract_id,

        -- Strings
        start_date_change_reason,

        -- Timestamps
        start_date_pushed_at_final as start_date_pushed_at,
        previous_start_date,
        new_start_date

    from reason_cte
    where
        new_start_date > '2023-01-01' -- Keep model from 2023 onwards
        and previous_start_date != new_start_date

)

select *
from final
