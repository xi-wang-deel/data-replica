-- tmp_sales_crediting_partners_arr.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    unique_key = 'uid',
    tags = ['daily']
) }}

/*
    Temporary model for Ali Idris. Uses custom logic applicable for Q2 2025 and prior, only for review purposes.
    Models will likely be removed by Q4 2025.
 */

with arr_comp as (
    select * from {{ ref('int_sales_my_sales_arrs') }}
    where credit_status != 'specialist'
),

products as (
    select * from {{ ref('revenue_streams') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

first_cred_per_product as (
    select
        ac.account_id,
        rs.primary_product_code,
        min(ac.crediting_date) as first_credit_date
    from arr_comp as ac

        left join products as rs
            on ac.revenue_stream_id = rs.revenue_stream_id
    where
        ac.is_credited
    group by all
),

distinct_pro_working as (
    select
        partner_relationship_id,
        partner_relationship_name,
        credited_partner_account_owner_id as partner_account_owner_id,
        credited_partner_account_owner_email as partner_account_owner_email,
        credited_partner_account_owner_name as partner_account_owner_name,
        credited_partner_account_owner_manager_name as partner_account_owner_manager_name,
        account_id,
        partner_account_id,
        partner_account_name,
        partner_type,
        opportunity_id,
        opportunity_name,
        credit_from_date,
        partner_manager_attribution_value,
        min(credit_from_date) over (partition by account_id, partner_account_owner_id) as first_credit_from_date,
        row_number()
            over (partition by account_id, partner_account_owner_id order by partner_manager_attribution_value desc, partner_type_order asc)
            as rn_for_distinct_pro
    from {{ ref('tmp_sales_crediting_resellers_pros') }}
),

final as ( -- the order here has been requested by the stakeholder
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ac.credit_id', 'dp.partner_relationship_id']) }} as uid,
        ac.account_id,
        ac.company_name,
        ac.crediting_month,
        ac.crediting_date,
        dp.first_credit_from_date,
        coalesce(ac.crediting_window_start, a.crediting_window_start_date) as crediting_window_start_,
        coalesce(ac.crediting_window_end, a.crediting_window_end_date) as crediting_window_end_,
        datediff(day, crediting_window_start_, crediting_window_end_) as credit_window_length,
        dateadd(day, credit_window_length, crediting_window_end_) as expansion_crediting_window_end,
        ac.credit_status,
        ac.revenue_stream_id,
        fcp.first_credit_date is not null as is_first_credit_for_product,
        case
            when is_first_credit_for_product then 'cross_sell'
            else 'existing_product'
        end as revenue_type,
        ac.crediting_value_rule,
        p.primary_product_code,
        dp.partner_relationship_id,
        dp.partner_relationship_name,
        dp.partner_account_id,
        dp.partner_account_name,
        dp.partner_account_owner_id,
        dp.partner_account_owner_name,
        dp.partner_account_owner_email,
        dp.partner_account_owner_manager_name,
        dp.partner_type,
        dp.partner_manager_attribution_value,
        ac.is_credited as is_sales_rep_credited,
        a.segment_rev_ops,
        coalesce(
            p.primary_product_code in ('gp', 'peo', 'usp', 'eng')
            and (
                (
                    a.segment_rev_ops = 'MM'
                    and ac.crediting_date <= crediting_window_start_ + interval '12 months'
                )
                or a.segment_rev_ops = 'ENT'
            ),
            false
        ) as is_sor_extension, -- SOR Window extension condition: MM for 12 months and ENT unbounded for SOR products

        case
            when dp.partner_type = 'Reseller' then true
            when ac.crediting_date <= crediting_window_end_ then true
            when is_sor_extension then true
            when
                (
                    ac.crediting_date > crediting_window_end_
                    and is_first_credit_for_product
                    and dp.partner_type != 'Partner - Opportunity Support'
                    and ac.crediting_date <= expansion_crediting_window_end
                )
                then true
            else false
        end as is_partner_credit_due,
        ac.credited_arr,
        ac.credited_mrr,
        iff(is_partner_credit_due, ac.credited_arr * dp.partner_manager_attribution_value, 0) as partner_crediting_arr

    from arr_comp as ac

        left join products as p
            on ac.revenue_stream_id = p.revenue_stream_id

        left join first_cred_per_product as fcp
            on
                ac.account_id = fcp.account_id
                and p.primary_product_code = fcp.primary_product_code
                and ac.crediting_date = fcp.first_credit_date

        left join accounts as a
            on ac.account_id = a.account_id

        inner join distinct_pro_working as dp
            on
                ac.account_id = dp.account_id
                and ac.crediting_date >= dp.first_credit_from_date
                and dp.rn_for_distinct_pro = 1
)

select * from final
