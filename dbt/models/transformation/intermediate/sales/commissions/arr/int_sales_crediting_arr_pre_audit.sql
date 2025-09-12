-- int_sales_crediting_arr_pre_audit.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}


with sales_crediting_arr as (
    select
        *,
        current_date as snapshot_date,
        true as is_live
    from {{ ref('int_sales_crediting_arr_live') }}
),

owner_meta as (
    select *
    from {{ ref('int_sales_crediting_owner_meta') }}
),

new_infra_pre_audit as (
    select
        c.uid,
        row_number() over (order by c.crediting_date, c.organization_id, c.contract_id, c.crediting_value_rule, c.uid) as id,
        c.account_id,
        c.company_name,
        c.organization_id,
        c.crediting_owner_type,
        c.crediting_owner_user_id as crediting_owner_id,
        c.core_credit_id,

        -- credit info 
        c.contract_id,
        c.crediting_date::date as crediting_date,
        c.crediting_month::date as crediting_month,
        c.contract_category,
        c.crediting_value_rule,
        c.revenue_stream_id,
        c.revenue_stream_name,
        c.crediting_mrr,
        c.crediting_arr,

        -- account info
        c.crediting_window_start,
        c.crediting_window_end,

        -- owner info
        u.crediting_owner_email,
        u.crediting_owner_name,
        case
            when c.crediting_owner_type = 'SPECIALIST' then 'Solutions Consultant'
            else u.crediting_role
        end as crediting_role,
        u.crediting_owner_job_title,
        u.crediting_owner_manager,
        case
            when c.crediting_owner_type = 'SPECIALIST' then 'specialist'
            when c.crediting_owner_subtype = 'AE' then 'new'
            when u.crediting_role = 'Expansion' then 'expansion'
            when crediting_owner_id is not null and c.crediting_window_start is null
                then 'new' -- When crediting window haven't started yet - applicable for HRIS
            when c.crediting_window_end is null
                then null
            when c.crediting_date <= c.crediting_window_end
                then 'new'
            else 'expansion'
        end as crediting_status,
        c.is_primary_territory,

        -- miscellaneous info
        c.snapshot_date,
        c.is_live,
        c.is_admin_synced,
        false as is_audit_override,
        null as audit_file_row,
        case
            when c.crediting_owner_subtype = 'AE' then true
            when
                u.crediting_owner_job_title like 'Account Executive%'
                and u.segment = 'SMB'
                and u.sub_segment = 'SMB1'
                and c.crediting_value_rule = 'engage' then false
            when crediting_status = 'specialist' and c.crediting_date <= c.crediting_window_end then true
            when u.crediting_role = 'Expansion' then true
            when u.crediting_role = 'New Business' and crediting_status = 'new' then true
            when u.crediting_role = 'Both' then true
            when c.revenue_stream_id = '-1' and crediting_status = 'specialist' then true
            else false
        end as is_credit_status_due,
        case
            when not is_credit_status_due then false
            when crediting_status = 'specialist' and is_credit_status_due then true
            when u.crediting_role != 'Expansion' then true -- NB AEs get credits for any territory
            when c.is_primary_territory then true
            else false
        end as is_credited,
        c.current_date_crediting_date, -- needed in this model as it's used in audits.
        'live_data' as data_source

    from sales_crediting_arr as c

        left join owner_meta as u
            on
                c.crediting_owner_user_id = u.crediting_owner_id
                and c.current_date_crediting_date = u.partition_date
),

historical_data as ( -- adding historical data in here to give full history in our records
    select
        uid,
        id,
        account_id,
        company_name,
        organization_id,
        crediting_owner_type,
        crediting_owner_id,
        null as core_credit_id,
        contract_id,
        crediting_date,
        crediting_month,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        null as revenue_stream_name, -- historical data doesn't have this field
        crediting_mrr,
        crediting_arr,
        crediting_window_start,
        crediting_window_end,
        crediting_owner_email,
        crediting_owner_name,
        crediting_role,
        crediting_owner_job_title,
        crediting_owner_manager,
        crediting_status,
        is_primary_territory,
        snapshot_date,
        is_live,
        is_admin_synced,
        is_audit_override,
        audit_file_row,
        is_credit_status_due,
        is_credited,
        null as current_date_crediting_date,
        'historical_snapshot' as data_source
    from {{ ref('stg_deel_historical_data__rpt_sales_crediting_arr') }}
),

final as (
    select * from new_infra_pre_audit where uid not in (select historical_data.uid from historical_data) -- making sure we're not double counting credits

    union all

    select * from historical_data
)

select * from final
