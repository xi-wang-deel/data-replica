-- mnt_sales_crediting_bookings_change_rate
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

-- This is a env variable that allows to set a higher thresholds when necessary
-- For instance, policy changes or other expected mass changes
{% set threshold = var('change_rate', 0.05) %}

with

-- 1. Snapshot treatment

-- 1.1. Filter, dedup, and min/max dates
snapshot_dedup as (
    select
        uid,
        min(dbt_valid_from) as dbt_valid_from,
        -- If dbt_valid_to is null, it means it is still valid
        max(coalesce(dbt_valid_to, current_timestamp())) as dbt_valid_to,
        max(dbt_updated_at) as dbt_updated_at
    from {{ ref('export_deel_snowflake__sales_crediting_bookings_live') }}
    -- Only for previous month
    where crediting_date >= date_trunc('month', current_date) - interval '1 month'
        and crediting_date < date_trunc('month', current_date)
    group by uid
),

-- 1.2. Get the timestamp of the last update
last_snapshot_update as (
    select 
        max(dbt_updated_at) as last_update
    from snapshot_dedup
),

-- 2. Insertions: 
--  Flag as new records the ones that were inserted on the table in the 24h before the last update
new_records as (
    select
        snapshot_dedup.*,
        last_snapshot_update.last_update,
        dbt_valid_from >= last_update - interval '24 hours' as is_new_record
    from snapshot_dedup
    cross join last_snapshot_update
),


-- 3. Deletions
--  Records that are not in pre_audit anymore were deleted
deletion_check as (
    select        
        nr.*,
        pa.uid as uid_pre_audit,
        pa.uid is null and dbt_valid_to >= last_update - interval '24 hours' as is_deleted_record
    from new_records as nr
    left join {{ ref('int_sales_crediting_bookings_pre_audit') }} as pa
        on nr.uid = pa.uid
),


-- 4. Rates
rates as (
    select
        count(distinct uid) as all_records,
        count(distinct case when is_new_record then uid end) as new_records,
        new_records * 1.0 / nullif(count(distinct uid), 0) as insertion_rate,
        count(distinct case when is_deleted_record then uid end) as deleted_records,
        deleted_records * 1.0 / nullif(count(distinct uid), 0) as deletion_rate,
        coalesce(insertion_rate, 0) + coalesce(deletion_rate, 0) as change_rate,
        max(last_update) as change_timestamp,
        {{ threshold }} as threshold
    from deletion_check
),


-- 5. Final test: returns true if the change rate is above the threshold
final as (
    select
        case 
            -- Suppressing alert logic on the 1st day of the month because mass deletions are expected
            when day(current_date) = 1 then false
            else change_rate > {{ threshold }}
        end as is_mass_change,
        rates.*
    from rates
)

select * from final
