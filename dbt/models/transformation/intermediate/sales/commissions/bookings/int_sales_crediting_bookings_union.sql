-- int_sales_crediting_bookings_union
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

{% set years = ["2", "3","4", "5",] %}


with order_form_yearly as (
    select
        account_id,
        opportunity_id,
        is_superseding,
        is_sales_led_renewal,
        product_code,
        product_name_sfdc,
        max(product_credit_type) as product_credit_type,
        min(product_first_start_date) as product_first_start_date,
        iff(
            is_superseding or is_sales_led_renewal,
            sum(iff(product_year = 1, compensation_incremental_usd, 0)),
            sum(iff(product_year = 1, committed_revenue_usd, 0))
        ) as year_1,
        {% for year_value in years %}
            iff(
                is_superseding,
                sum(iff(product_year = '{{ year_value }}', compensation_incremental_usd, 0)),
                sum(iff(product_year = '{{ year_value }}', committed_revenue_usd, 0))
            ) as year_{{ year_value }},
        {% endfor %}
        sum(committed_revenue_usd) as total_commitment_usd,
        sum(compensation_past_committed_usd) as prior_commitment_usd,
        iff(is_superseding or is_sales_led_renewal, sum(compensation_incremental_usd), 0) as incremental_commitment_usd
    from {{ ref('int_order_form_products_monthly') }}
    group by all
),

order_form_details as (
    select
        opportunity_id,
        opportunity_stage,
        opportunity_owner_id,
        opportunity_type,
        original_opportunity_id,
        is_renewed,
        global_payroll_account_owner_id,
        opportunity_hr_solutions_consultant_id,
        global_payroll_solution_engineer_user_id,
        peo_solutions_consultant_id,
        account_owner_id,
        quote_number,
        quote_status,
        deal_room_status,
        prepaid_contract_ids,
        quote_payment_frequency,
        quote_agreement_term,
        first_contract_created_date_local::date as first_contract_created_date,
        first_payment_date_local::date as first_payment_date,
        billing_term,
        coalesce(is_superseded, false) as is_superseded,
        coalesce(has_valid_contract, false) as has_valid_contract,
        organization_ids_array,
        organization_ids as org_ids_with_contracts,
        signed_date::date as signed_date,
        closed_won_date::date as closed_won_date,
        (opportunity_stage = 'Closed Won') as is_closed_won,
        is_paid as is_payment_initiated,
        (billing_term = 'Monthly in Arrears') as is_monthly_in_arrears
    from {{ ref('int_order_forms') }}
),

credit_working as (
    select
        --IDs
        borg.organization_id,
        ofy.account_id,
        ofy.opportunity_id,
        ofd.opportunity_owner_id,
        ofd.original_opportunity_id,
        ofd.global_payroll_account_owner_id,
        ofd.opportunity_hr_solutions_consultant_id,
        ofd.global_payroll_solution_engineer_user_id,
        ofd.peo_solutions_consultant_id,
        ofd.account_owner_id,
        ofd.prepaid_contract_ids,

        -- STRINGS
        coalesce(sda.account_name, borg.name) as company_name,
        ofd.opportunity_stage,
        ofd.quote_status,
        ofd.deal_room_status,
        ofy.product_name_sfdc,
        pcm.product_category_comp,
        ofy.product_credit_type,
        pcm.is_product_credit_eligible,
        pcm.is_product_sor,
        ofy.product_code,
        pcm.primary_product_code,
        case
            when ofy.is_superseding and ofy.total_commitment_usd > 0 and ofy.prior_commitment_usd = 0
                then 'added'
            when ofy.is_superseding and ofy.total_commitment_usd = 0 and ofy.prior_commitment_usd > 0
                then 'removed'
            when ofy.is_superseding and ofy.total_commitment_usd = ofy.prior_commitment_usd
                then 'flat'
            when ofy.is_superseding and ofy.total_commitment_usd > ofy.prior_commitment_usd
                then 'expanded'
            when ofy.is_superseding and ofy.total_commitment_usd < ofy.prior_commitment_usd
                then 'retracted'
            when not ofy.is_superseding
                then 'na'
        end as superseding_product_type,

        -- NUMERICS
        ofd.quote_number,
        ofd.quote_payment_frequency,
        ofd.quote_agreement_term,
        ofy.year_1,
        ofy.year_2,
        ofy.year_3,
        ofy.year_4,
        ofy.year_5,
        ofy.total_commitment_usd,
        ofy.prior_commitment_usd,
        ofy.incremental_commitment_usd,

        -- DATES
        ofd.closed_won_date,
        ofd.signed_date,
        ofd.first_contract_created_date,
        ofd.first_payment_date,
        date_trunc('month', ofy.product_first_start_date) as product_first_start_month,

        --BOOLEANS
        ofy.is_superseding,
        ofy.is_sales_led_renewal,
        ofd.is_superseded,
        ofd.is_renewed,
        ofd.has_valid_contract,
        (ofd.signed_date is not null) as is_signed,
        ofd.is_closed_won,
        (ofd.first_contract_created_date is not null) as is_synced,
        ofd.is_payment_initiated,
        ofd.is_monthly_in_arrears,
        case
            when borg.organization_id is null and ofd.organization_ids_array is not null
                then true
            when borg.organization_id is not null and ofd.organization_ids_array is null
                then false
            else not array_contains(borg.organization_id, ofd.organization_ids_array)
        end as is_contract_in_other_org


    from order_form_yearly as ofy

        left join {{ ref('stg_seeds_business_units_product_code_mapping') }} as pcm
            on ofy.product_code = pcm.domain_product_name

        left join order_form_details as ofd
            on ofy.opportunity_id = ofd.opportunity_id

        left join {{ ref('base_organization') }} as borg
            on ofy.account_id = borg.account_id

        left join {{ ref('stg_salesforce_deel__accounts') }} as sda
            on ofy.account_id = sda.account_id

    where
        not (ofy.total_commitment_usd = 0 and ofy.prior_commitment_usd = 0)
        and ofd.opportunity_type != 'Auto-Renewal'
),

deel_it_credits as (
    select * exclude (uid)
    from {{ ref('int_sales_crediting_bookings_deel_it') }}
),

union_deel_core as (
    select
        'CORE' as crediting_owner_type,
        'CORE' as crediting_owner_subtype,
        *
    from credit_working
    where
        opportunity_owner_id not in ( -- SCs could also be Opp Owners but they can only get SPECIALIST credit
            coalesce(global_payroll_account_owner_id, ''),
            coalesce(opportunity_hr_solutions_consultant_id, ''),
            coalesce(global_payroll_solution_engineer_user_id, ''),
            coalesce(peo_solutions_consultant_id, '')
        )

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ACCOUNT_OWNER' as crediting_owner_subtype,
        *
    from credit_working
    where product_category_comp in ('GP', 'US_PAYROLL', 'PEO', 'ENGAGE', 'DEEL_ATS', 'DEEL_WFP', 'DEEL_COMP')

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'SOLUTIONS_ENGINEER' as crediting_owner_subtype,
        *
    from credit_working
    where product_category_comp in ('GP', 'US_PAYROLL')
),

union_deel_it as (
    select
        'CORE' as crediting_owner_type,
        'CORE' as crediting_owner_subtype,
        *
    from deel_it_credits

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ACCOUNT_OWNER' as crediting_owner_subtype,
        *
    from deel_it_credits
),

union_data as (
    select
        crediting_owner_type,
        crediting_owner_subtype,

        --IDs
        organization_id::int::text as organization_id,
        account_id,
        opportunity_id,
        opportunity_owner_id,
        original_opportunity_id,
        global_payroll_account_owner_id,
        opportunity_hr_solutions_consultant_id,
        global_payroll_solution_engineer_user_id,
        peo_solutions_consultant_id,
        account_owner_id,
        prepaid_contract_ids,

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
        superseding_product_type,

        -- NUMERICS
        quote_number,
        quote_payment_frequency,
        quote_agreement_term,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        total_commitment_usd,
        prior_commitment_usd,
        incremental_commitment_usd,

        -- DATES
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,
        product_first_start_month,

        --BOOLEANS
        is_superseding,
        is_sales_led_renewal,
        is_superseded,
        is_renewed,
        has_valid_contract,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        is_monthly_in_arrears,
        is_contract_in_other_org
    from union_deel_core

    union all

    select
        crediting_owner_type,
        crediting_owner_subtype,

        --IDs
        organization_id,
        account_id,
        opportunity_id,
        opportunity_owner_id,
        original_opportunity_id,
        global_payroll_account_owner_id,
        opportunity_hr_solutions_consultant_id,
        global_payroll_solution_engineer_user_id,
        peo_solutions_consultant_id,
        account_owner_id,
        prepaid_contract_ids,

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
        superseding_product_type,

        -- NUMERICS
        quote_number,
        quote_payment_frequency,
        quote_agreement_term,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        total_commitment_usd,
        prior_commitment_usd,
        incremental_commitment_usd,

        -- DATES
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,
        product_first_start_month,

        --BOOLEANS
        is_superseding,
        is_sales_led_renewal,
        is_superseded,
        is_renewed,
        has_valid_contract,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        is_monthly_in_arrears,
        is_contract_in_other_org
    from union_deel_it
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['organization_id', 'opportunity_id', 'product_name_sfdc', 'crediting_owner_subtype', 'product_credit_type']) }}
            as uid,
        *
    from union_data
)

select * from final
qualify row_number() over (partition by uid order by product_code) = 1
