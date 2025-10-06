-- int_sales_crediting_bookings_deel_it.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
) }}

with deel_it_bookings as (
    select
        *,
        iff(order_form_signed_date is not null, true, false) as is_signed
    from {{ ref('int_salesforce_opportunities') }}
    where deal_type = 'Deel IT'
),

line_items as (
    select
        b.*,
        a.account_owner_id,
        bo.organization_id::int::text as organization_id,
        coalesce(bo.account_name, a.account_name, bo.name) as company_name,
        coalesce(li.order_form_start_date, b.order_form_start_date) as product_start_date,
        coalesce(li.order_form_end_date, b.order_form_start_date) as product_end_date,
        li.cross_sell_eligibility as product_cross_sell_eligibility,
        case
            when lower(li.cross_sell_eligibility) = 'existing'
                then 'existing_product'
            when pcm.product_category_comp = 'OTHER'
                then 'na'
            when lower(li.cross_sell_eligibility) = 'cross-sell'
                then 'cross_sell'
        end as product_credit_type,
        li.dealhub_quantity as product_quantity,
        li.order_form_duration,
        pr.product_name,
        regexp_replace(li.order_form_year, '[^0-9]') as of_year,
        coalesce(of_year, 1) as product_year,
        li.dealhub_quantity,
        li.line_item_quantity,
        li.total_price,
        li.total_price / li.order_form_duration as committed_usd,
        pcm.product_category_comp,
        pcm.is_product_credit_eligible,
        pcm.is_product_sor,
        pr.product_code,
        pcm.primary_product_code

    from deel_it_bookings as b

        left join {{ ref('stg_salesforce_deel__opportunity_line_items') }} as li
            on b.opportunity_id = li.opportunity_id

        left join {{ ref('stg_salesforce_deel__product_info') }} as pr
            on li.product_id = pr.product_name_id

        left join {{ ref('stg_seeds_business_units_product_code_mapping') }} as pcm
            on pr.product_code = pcm.domain_product_name

        left join {{ ref('stg_salesforce_deel__accounts') }} as a
            on b.account_id = a.account_id

        left join {{ ref('base_organization') }} as bo
            on b.account_id = bo.account_id

    where b.deal_room_status = 'WON'
),

credits as (
    select
        account_id,
        organization_id,
        company_name,
        account_owner_id,
        opportunity_id,
        stage_name as opportunity_stage,
        opportunity_name,
        opportunity_owner_id,
        product_code,
        primary_product_code,
        product_name as product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_credit_eligible,
        is_product_sor,
        is_signed,
        order_form_signed_date::date as order_form_signed_date,
        quote_id,
        quote_number,
        quote_status,
        deal_room_status,
        quote_payment_frequency,
        quote_agreement_term,
        closed_won_date,
        billing_term,
        min(product_start_date) as product_start_date,
        sum(iff(product_year = 1, total_price, 0)) as year_1,
        sum(iff(product_year = 2, total_price, 0)) as year_2,
        sum(iff(product_year = 3, total_price, 0)) as year_3,
        sum(iff(product_year = 4, total_price, 0)) as year_4,
        sum(iff(product_year = 5, total_price, 0)) as year_5
    from line_items
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'opportunity_id', 'product_name_sfdc']) }} as uid,
        organization_id,
        account_id,
        opportunity_id,
        opportunity_owner_id,
        null as original_opportunity_id,
        null as global_payroll_account_owner_id,
        null as opportunity_hr_solutions_consultant_id,
        null as global_payroll_solution_engineer_user_id,
        null as peo_solutions_consultant_id,
        account_owner_id,
        'na' as prepaid_contract_ids,

        -- STRINGS
        company_name,
        opportunity_stage,
        quote_status,
        deal_room_status,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_credit_eligible,
        is_product_sor,
        product_code,
        primary_product_code,
        null as superseding_product_type,

        -- NUMERICS
        quote_number,
        quote_payment_frequency,
        quote_agreement_term,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        (year_1 + year_2 + year_3 + year_4 + year_5) as total_commitment_usd,
        0 as prior_commitment_usd,
        0 as incremental_commitment_usd,

        -- DATES
        closed_won_date,
        order_form_signed_date as signed_date,
        order_form_signed_date as first_contract_created_date,
        order_form_signed_date as first_payment_date,
        date_trunc('month', product_start_date) as product_first_start_month,

        -- BOOLEANS
        false as is_superseding,
        false as is_sales_led_renewal,
        false as is_superseded,
        false as is_renewed,
        is_signed as has_valid_contract,
        is_signed,
        (opportunity_stage = 'Closed Won') as is_closed_won,
        (first_contract_created_date is not null) as is_synced,
        (first_payment_date is not null) as is_payment_initiated,
        (billing_term = 'Monthly in Arrears') as is_monthly_in_arrears,
        false as is_contract_in_other_org

    from credits
    where not total_commitment_usd = 0
)

select * from final
qualify row_number() over (partition by uid order by product_code) = 1
