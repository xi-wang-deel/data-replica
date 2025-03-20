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
        c.t_crediting_date as crediting_date,
        date_trunc(month, c.t_crediting_date) as crediting_month,
        c.crediting_mrr,
        c.crediting_mrr * 12 as crediting_arr,

        -- account info
        bo.crediting_window_start,
        bo.crediting_window_end,
        coalesce((a.ae_territory_designation is null or a.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        (bo.account_id is not null) as is_admin_synced,
        coalesce(bo.account_name, bo.name) as company_name,
        case
            when c.t_crediting_date > la.max_attribution_date then la.max_attribution_date -- Sometimes current and previous day might be missing form the Accts daily model
            else c.t_crediting_date
        end as current_date_crediting_date, -- this is needed to make sure we have data for the current day. We need the data at the end of each day but for the current day we take the latest snapshot in daily
        c.contract_id_str

    from credits as c

        left join {{ ref('base_organization') }} as bo
            on c.organization_id = bo.organization_id

        left join latest_attribution_date as la
            on true

        left join account_attribution as a
            on
                c.organization_id = a.organization_id
                and current_date_crediting_date = a.partition_date
)

select * from final
