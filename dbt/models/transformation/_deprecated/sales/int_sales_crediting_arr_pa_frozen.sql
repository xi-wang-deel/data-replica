-- int_sales_crediting_arr_pa_frozen.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly'],
    enabled = false
) }}


with sales_crediting_arr_frozen as ( -- Get the snapshot of each month on the 3 business day of the following month
    select
        * exclude (partition_date, unique_key, crediting_owner_type, core_credit_id),
        partition_date as snapshot_date,
        false as is_live
    from {{ ref('int_sales_crediting_arr_daily') }}
    where
        dayofweekiso(partition_date) not in (6, 7) -- Remove weekend snapshots
        and date_trunc(month, crediting_date) = date_trunc(month, partition_date) - interval '1 month' -- Take only prior month to the snapshot date
        and crediting_owner_type = 'CORE' -- This model still runs the legacy infra where we didn't have specialist credits
    qualify dense_rank() over (partition by date_trunc(month, partition_date) order by partition_date) = 3 -- Takes 3rd business day
),

sales_crediting_arr as (
    select * from sales_crediting_arr_frozen
    qualify row_number() over (partition by uid order by snapshot_date) = 1 -- Takes the earliest date if there are 2 in the frozen


    union all

    select
        * exclude (crediting_owner_type, core_credit_id),
        current_date as snapshot_date,
        true as is_live
    from {{ ref('int_sales_crediting_arr_live') }}
    where
        crediting_month not in (select distinct sales_crediting_arr_frozen.crediting_month from sales_crediting_arr_frozen)
        and uid not in (select distinct sales_crediting_arr_frozen.uid from sales_crediting_arr_frozen)
        and crediting_owner_type = 'CORE' -- This model still runs the legacy infra where we didn't have specialist credits
),

owner_meta as (
    select *
    from {{ ref('int_sales_crediting_owner_meta') }}
),

account_attribution as (
    select *
    from {{ ref('int_salesforce_accounts_daily') }}
),


final as (
    select
        c.uid,
        row_number() over (order by c.crediting_date, c.organization_id, c.contract_id, c.crediting_value_rule, c.uid) as id,
        c.account_id,
        c.company_name,
        c.organization_id,
        c.crediting_owner_user_id as crediting_owner_id,

        -- credit info 
        coalesce(round(c.contract_id, 0)::string, c.contract_id_str) as contract_id, -- needed to pull in the contract_id for deel it which is a string
        c.crediting_date::date as crediting_date,
        c.crediting_month::date as crediting_month,
        c.contract_category,
        c.crediting_value_rule,
        c.revenue_stream_id,
        c.crediting_mrr,
        c.crediting_arr,

        -- account info
        c.crediting_window_start,
        c.crediting_window_end,

        -- owner info
        u.crediting_owner_email,
        u.crediting_owner_name,
        u.crediting_role,
        u.crediting_owner_job_title,
        u.crediting_owner_manager,
        case
            when u.crediting_role = 'Expansion' then 'Expansion'
            when crediting_owner_id is not null and c.crediting_window_start is null
                then 'New' -- When crediting window haven't started yet - applicable for HRIS
            when c.crediting_window_end is null
                then null
            when c.crediting_date <= c.crediting_window_end
                then 'New'
            else 'Expansion'
        end as crediting_status,
        c.is_primary_territory,

        -- miscellaneous info
        c.snapshot_date,
        c.is_live,
        c.is_admin_synced,
        false as is_audit_override,
        null as audit_file_row,
        case
            when u.crediting_role = 'Expansion' then true
            when u.crediting_role = 'New Business' and crediting_status = 'New' then true
            when u.crediting_role = 'Both' then true
            else false
        end as is_credit_status_due,
        is_credit_status_due and c.is_primary_territory as is_credited,
        c.current_date_crediting_date -- needed in this model as it's used in audits.

    from sales_crediting_arr as c

        left join account_attribution as a
            on
                c.organization_id = a.organization_id
                and c.crediting_window_end = a.partition_date

        left join owner_meta as u
            on
                c.crediting_owner_user_id = u.crediting_owner_id
                and c.current_date_crediting_date = u.partition_date

)

select * from final
