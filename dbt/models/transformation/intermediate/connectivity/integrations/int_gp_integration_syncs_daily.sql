-- int_gp_integration_syncs_daily.sql

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

-- last gp sync per day per employee
with gp_syncs as (

    select *
    from {{ ref('int_integration_syncs_unioned') }}
    where
        is_gp_resource = true
        and external_employee_id is not null
    qualify
        row_number() over (partition by external_employee_id, sync_created_at::date order by sync_created_at desc) = 1
),

enriched_syncs as (

    select
        *,
        lag(sync_status) over (partition by external_employee_id order by sync_created_at) as prev_sync_status,
        lead(sync_status) over (partition by external_employee_id order by sync_created_at) as next_sync_status,
        lead(sync_created_at) over (partition by external_employee_id order by sync_created_at) as next_sync_created_at,
        last_value(sync_status) over (partition by external_employee_id order by sync_created_at) as last_sync_status,
        row_number() over (partition by external_employee_id order by sync_created_at desc) as row_num,

        --  the group of sync failures should reset when prev_sync_status is sync_completed
        case
            when lag(sync_status) over (partition by external_employee_id order by sync_created_at) = 'sync_completed' then 1
            else 0
        end as reset_group

    from gp_syncs

),

sync_errors as (
    select
        *,
        -- marking consecutive sync failure groups
        case
            when sync_status = 'sync_failed' then sum(reset_group) over (partition by external_employee_id order by sync_created_at)
        end as error_group
    from enriched_syncs
),

processed_syncs as (

    select
        *,
        case
            when sync_status = 'sync_failed' and next_sync_status = 'sync_failed' then true
            when sync_status = 'sync_failed' and next_sync_status = 'sync_completed'
                then
                    -- if sync_completed time is > 1 day after sync_failed time, it is outstanding
                    case when next_sync_created_at > sync_created_at + interval '1 day' then true else false end  -- noqa: ST02
            when sync_status = 'sync_completed' then false
            when sync_status = 'sync_failed' then true
            else false
        end as is_outstanding,

        iff(last_sync_status = 'sync_failed' and row_num = 1, true, false) as is_now_outstanding,

        -- finding the first failed sync within a group of sync failures
        case when sync_status = 'sync_failed' then min(sync_created_at) over (partition by external_employee_id, error_group) end
            as sync_group_first_failed_at,

        iff(sync_status = 'sync_failed' and next_sync_status = 'sync_completed', next_sync_created_at, null) as last_item_in_sync_group_resolved_at,

        case
            when sync_status = 'sync_failed' then max(last_item_in_sync_group_resolved_at) over (partition by external_employee_id, error_group)
        end as sync_group_resolved_at,

        iff(sync_group_resolved_at is not null, true, false) as is_resolved,
        iff(
            sync_status = 'sync_failed' and next_sync_status = 'sync_completed'
            and sync_group_resolved_at::date <= sync_group_first_failed_at::date + interval '1 day',
            true,
            false
        ) as is_resolved_next_date,
        iff(
            sync_status = 'sync_failed' and next_sync_status = 'sync_completed'
            and sync_group_resolved_at::date <= sync_group_first_failed_at::date + interval '3 day',
            true,
            false
        ) as is_resolved_next_3d,

        datediff(day, sync_group_first_failed_at, sync_group_resolved_at) as number_of_days_to_resolve,

        -- last day ignored when finding the datediff as the next day's row can get a different status
        iff(is_now_outstanding, datediff(day, sync_group_first_failed_at, current_date - 1), null) as number_of_days_still_outstanding,

        case
            when sync_status = 'sync_failed' then
                rank() over (partition by external_employee_id, error_group order by sync_created_at)
        end as rank_error_group,

        case
            when sync_status = 'sync_failed' then
                rank() over (partition by external_employee_id, error_group order by sync_created_at desc)
        end as desc_rank_error_group,

        iff(desc_rank_error_group = 1, true, false) as is_last_in_error_group

    from sync_errors

),

final as (

    select
        -- IDs
        sync_id,
        resource_id,
        integration_id,
        external_employee_id,
        raw_external_employee_id,
        legal_entity_id,
        contract_id,
        organization_id,

        -- Strings
        integration_name,
        'gp' as integration_segment,
        sync_status,
        sync_item,
        error_message,
        error_type,
        error_category,

        -- Numerics
        number_of_days_to_resolve,
        number_of_days_still_outstanding,
        rank_error_group,

        -- Booleans
        is_synced,
        is_outstanding,
        is_now_outstanding,
        is_resolved,
        is_resolved_next_date,
        is_resolved_next_3d,
        is_deleted,
        is_last_in_error_group,
        has_solution,

        -- Timestamps
        sync_created_at,
        sync_group_first_failed_at,
        sync_group_resolved_at as resolved_at

    from processed_syncs

)

select * from final
