-- int_sales_crediting_arr_live.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}


with credits as (
    select *
    from {{ ref('int_sales_crediting_arr_union') }}
),

account_attribution as (
    select *
    from {{ ref('int_salesforce_accounts_daily') }}
    where partition_date >= '2024-05-01'
),

final as (
    select
        -- ids
        c.uid,
        c.organization_id,
        a.account_id,
        c.contract_id,
        a.account_owner_id as crediting_owner_user_id,

        -- credit info
        c.contract_category,
        c.crediting_value_rule,
        c.revenue_stream_id,
        c.crediting_date,
        date_trunc(month, c.crediting_date) as crediting_month,
        c.crediting_mrr,
        c.crediting_mrr * 12 as crediting_arr,

        -- account info
        bo.crediting_window_start,
        bo.crediting_window_end,
        coalesce((a.ae_territory_designation is null or a.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        (bo.account_id is not null) as is_admin_synced,
        coalesce(bo.account_name, bo.name) as company_name,
        case
            when c.crediting_date = current_date then dateadd(day, -1, c.crediting_date)
            else c.crediting_date
        end as current_date_crediting_date -- this is needed to make sure we have data for the current day. We need the data at the end of each day but for the current day we take the latest snapshot in daily

    from credits as c

        left join {{ ref('base_organization') }} as bo
            on c.organization_id = bo.organization_id

        left join account_attribution as a
            on
                c.organization_id = a.organization_id
                and current_date_crediting_date = a.partition_date
)

select * from final
