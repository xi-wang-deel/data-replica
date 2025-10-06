-- rpt_sales_users_comp_by_day

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly'],
    enabled = false
) }}

with arr_credits as (
    select
        ac.*,
        coalesce(rs.primary_product_code, 'no_primary_product') as primary_product
    from {{ ref('rpt_sales_crediting_arr') }} as ac

        left join {{ ref('revenue_streams') }} as rs
            on ac.revenue_stream_id = rs.revenue_stream_id

    where ac.is_credited
),

booking_credits as (
    select
        cb.*,
        coalesce(cb.product_name_sfdc, unfrozen.product_name_sfdc) as product_name_sales,
        coalesce(cb.primary_product_code, pcm.primary_product_code) as primary_product

    from {{ ref('rpt_sales_crediting_bookings') }} as cb

        left join {{ ref('rpt_sales_crediting_bookings_original') }} as unfrozen
            on
                cb.uid = unfrozen.uid
                and unfrozen.uid is not null

        left join {{ ref('stg_salesforce_deel__product_info') }} as prod
            on
                product_name_sales = prod.product_name
                and prod.is_active

        left join {{ ref('stg_seeds_business_units_product_code_mapping') }} as pcm
            on prod.product_code = pcm.domain_product_name
    where
        cb.is_credited
        and cb.crediting_owner_type = 'CORE'
    qualify (row_number() over (partition by cb.uid order by cb.credit_at) = 1) -- this is needed as the join here is on product name not product code (cannot be code due to this being missing from the audit flow)

),

daily_users as (
    select
        partition_date,
        user_id,
        name
    from {{ ref('int_salesforce_users_daily') }}
    where
        is_active
        and partition_date >= '2024-06-01'
),

union_credits as (
    select
        {{ dbt_utils.generate_surrogate_key(['uid', 'is_audit_override', 'credit_date']) }} as credit_unique_key, -- noqa
        uid,
        credit_date,
        crediting_month,
        credited_owner_id,
        organization_id,
        year_1 as arr,
        primary_product,
        product_category_comp as prod_category,
        0 as arr_expansion,
        0 as arr_new_business,
        case
            when product_credit_type = 'cross_sell' then arr
            else 0
        end as acv_cross_sell,
        case
            when product_credit_type = 'existing_product' then arr
            else 0
        end as acv_lock_in,
        segment as credited_segment,
        region as credited_region,
        sub_region as credited_sub_region,
        credited_owner_team,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_manager_email_deelhr as credited_owner_current_manager_email_deelhr,
        credited_owner_job_title,
        is_audit_override
    from booking_credits

    union all

    select
        {{ dbt_utils.generate_surrogate_key(['uid', 'is_audit_override', 'credit_date']) }} as credit_unique_key, -- noqa
        uid,
        credit_date,
        crediting_month,
        credited_owner_id,
        organization_id,
        credited_arr as arr,
        primary_product,
        crediting_value_rule as prod_category,
        case
            when credit_status = 'Expansion' then arr
            else 0
        end as arr_expansion,
        case
            when credit_status = 'New' then arr
            else 0
        end as arr_new_business,
        0 as acv_cross_sell,
        0 as acv_lock_in,
        segment as credited_segment,
        region as credited_region,
        sub_region as credited_sub_region,
        credited_owner_team,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_current_manager_email_deelhr,
        credited_owner_job_title,
        is_audit_override
    from arr_credits
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['u.partition_date', 'u.user_id', 'prod_category', 'organization_id', 'credit_unique_key']) }} as unique_key, -- noqa
        u.partition_date as date,
        u.user_id as sales_rep_user_id,
        u.name as sales_rep_name,
        ac.organization_id,
        ac.primary_product,
        ac.prod_category,
        ac.credited_segment,
        ac.credited_region,
        ac.credited_sub_region,
        ac.credited_owner_team,
        ac.credited_owner_email,
        ac.credited_owner_manager,
        ac.credited_owner_current_manager_email_deelhr,
        ac.credited_owner_job_title,
        sum(ac.arr) as arr,
        sum(ac.arr_expansion) as arr_expansion,
        sum(ac.arr_new_business) as arr_new_business,
        sum(ac.acv_cross_sell) as acv_cross_sell,
        sum(ac.acv_lock_in) as acv_lock_in
    from daily_users as u

        left join union_credits as ac
            on
                u.user_id = ac.credited_owner_id
                and u.partition_date = ac.credit_date
    group by all
)

select * from final
