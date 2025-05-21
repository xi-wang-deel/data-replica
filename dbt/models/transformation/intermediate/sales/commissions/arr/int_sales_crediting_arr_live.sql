-- int_sales_crediting_arr_live.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}


with credits as (
    select
        * exclude (crediting_date),
        crediting_date::timestamp_tz as t_crediting_date --this is needed as the daily snapshot cannot have a data type change
    from {{ ref('int_sales_crediting_arr_union') }}
),

account_attribution as (
    select *
    from {{ ref('int_salesforce_accounts_daily') }}
),

latest_attribution_date as (
    select max(partition_date) as max_attribution_date
    from account_attribution
),

credits_core_sc as (
    select
        'CORE' as crediting_owner_type,
        null as crediting_owner_subtype,
        uid,
        * exclude (uid),
        null as core_credit_id
    from credits

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'GP' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        * exclude (uid),
        uid as core_credit_id
    from credits
    where
        contract_category = 'gp'
        and t_crediting_date >= '2025-04-01' -- Policy only started on April 2025

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ENGAGE' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        * exclude (uid),
        uid as core_credit_id
    from credits
    where
        crediting_value_rule = 'engage'
        and t_crediting_date >= '2025-04-01' -- Policy only started on April 2025
),

final as (
    select
        -- ids
        c.uid,
        c.organization_id,
        a.account_id,
        c.contract_id,
        c.crediting_owner_type,
        c.core_credit_id,
        case
            when c.crediting_owner_type = 'CORE' then a.account_owner_id
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then a.global_payroll_solutions_consultant_id
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'ENGAGE' then a.hris_solutions_consultant_id
        end as crediting_owner_user_id,

        -- credit info
        c.contract_category,
        c.crediting_value_rule,
        c.revenue_stream_id,
        c.t_crediting_date as crediting_date,
        date_trunc(month, c.t_crediting_date) as crediting_month,
        c.crediting_mrr,
        c.crediting_mrr * 12 as crediting_arr,

        -- account info
        case
            when c.crediting_owner_type = 'CORE' then bo.crediting_window_start
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then cw.gp_crediting_window_start_date
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'ENGAGE' then cw.eng_crediting_window_start_date
        end as crediting_window_start,
        case
            when c.crediting_owner_type = 'CORE' then bo.crediting_window_end
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then cw.gp_crediting_window_end_date
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'ENGAGE' then cw.eng_crediting_window_end_date
        end as crediting_window_end,

        coalesce((a.ae_territory_designation is null or a.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        (bo.account_id is not null) as is_admin_synced,
        coalesce(bo.account_name, bo.name) as company_name,
        case
            when c.t_crediting_date > la.max_attribution_date then la.max_attribution_date -- Sometimes current and previous day might be missing form the Accts daily model
            else c.t_crediting_date
        end as current_date_crediting_date, -- this is needed to make sure we have data for the current day. We need the data at the end of each day but for the current day we take the latest snapshot in daily
        c.contract_id_str

    from credits_core_sc as c

        left join {{ ref('base_organization') }} as bo
            on c.organization_id = bo.organization_id

        left join {{ ref('int_organization_sales_crediting_windows') }} as cw
            on c.organization_id = cw.organization_id

        left join latest_attribution_date as la
            on true

        left join account_attribution as a
            on
                c.organization_id = a.organization_id
                and current_date_crediting_date = a.partition_date
)

select * from final
