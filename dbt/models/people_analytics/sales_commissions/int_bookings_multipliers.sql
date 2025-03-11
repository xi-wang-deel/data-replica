-- int_bookings_multipliers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'sales_commissions',
    tags = ['hourly']
) }}

-- this model needs to replicate the calculation in MySales. Before doing updates please reach out to the MySales Dev Team

with my_sales_bookings as ( --data from MySales for Bookings with credit audits
    select
        my_sales_booking_id,
        credit_id,
        crediting_date,
        organization_id,
        company_name,
        prepaid_contract_ids,
        quote_payment_frequency,
        product_category_comp,
        first_contract_created_date,
        first_payment_date,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        crediting_owner_id,
        crediting_owner_job_title,
        credited_owner_email,
        credited_owner_name,
        opportunity_id,
        is_credited,
        is_signed,
        is_synced,
        is_payment_initiated,
        product_name_sfdc,
        product_credit_type,
        is_product_sor,
        has_valid_contract,
        crediting_month,
        crediting_owner_type,

        --logic for multi year deals
        (
            coalesce(year_1, 0)
            + (0.50 * coalesce(year_2, 0))
            + (0.25 * coalesce(year_3, 0))
            + (0.20 * coalesce(year_4, 0))
            + (0.15 * coalesce(year_5, 0))
        ) as multi_year_modified_credit,

        --aggregation of Total contract value for multi years
        (
            coalesce(year_1, 0)
            + coalesce(year_2, 0)
            + coalesce(year_3, 0)
            + coalesce(year_4, 0)
            + coalesce(year_5, 0)
        ) as years_total
    from {{ ref('stg_deel_public__my_sales_bookings') }}
    group by all
),

my_sales_bookings_audited_multipliers as ( --MySales Bookings Audited Multiplier to overide the calculation if needed
    select *
    from {{ ref('stg_deel_public__my_sales_bookings_audited_multipliers') }}
    qualify row_number() over (partition by opportunity_id order by created_at desc) = 1 --short term fix to remove duplicate rows while its being fix in postgres
),

quota_multipliers as ( --Seed with logic for Multiplier based on number of product categories
    select *
    from {{ ref('captivateiq_quota_multipliers') }}
),

product_count as ( -- aggregate individual products into product categories
    select
        opportunity_id,
        product_category_comp,
        max(is_product_sor) as has_sor,
        max(not is_product_sor) as has_core
    from my_sales_bookings
    group by opportunity_id, product_category_comp
),

bookings_product_count as ( --number of product categories per opportunity to calculate the Multiplier
    select
        opportunity_id,
        max(has_sor) as has_sor,
        max(has_core) as has_core,
        count(product_category_comp) as total_products,
        sum(case when has_sor then 1 else 0 end) as total_sor,
        sum(case when has_core and not has_sor then 1 else 0 end) as total_core
    from product_count
    group by opportunity_id
),

final as ( --calculate the inline product multiplier
    select
        b.*,
        case
            when b.crediting_owner_type = 'SPECIALIST' or b.product_credit_type = 'existing_product' or b.year_1 < 0 then 1
            else coalesce(
                audited_multipliers.multiplier_audited,
                qm.cross_sell_multiplier
            )
        end as multiplier,
        coalesce(b.multi_year_modified_credit * multiplier, b.multi_year_modified_credit) as modified_credit
    from my_sales_bookings as b

        left join my_sales_bookings_audited_multipliers as audited_multipliers
            on b.opportunity_id = audited_multipliers.opportunity_id

        inner join bookings_product_count as t on b.opportunity_id = t.opportunity_id

        left join quota_multipliers as qm
            on
                t.total_core = qm.core
                and t.total_sor = qm.sor
                and b.crediting_month >= qm.valid_from
                and b.crediting_month < qm.valid_until
)

select * from final
