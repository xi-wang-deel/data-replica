-- int_sales_crediting_bookings_live.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with unioned_data as (
    select * from {{ ref('int_sales_crediting_bookings_union') }}
),

final as (
    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'opportunity_id', 'product_name_sfdc', 'crediting_owner_subtype', 'product_credit_type']) }} as uid, -- noqa
        account_id,
        organization_id,

        -- booleans
        case
            when crediting_owner_type = 'CORE'
                then (
                    is_product_credit_eligible
                    and (
                        is_synced
                        and (is_payment_initiated)
                        and (has_valid_contract or is_superseded)
                    )
                )
            when crediting_owner_type = 'SPECIALIST'
                then (
                    is_product_credit_eligible
                    and (
                        is_signed
                        or is_synced
                    )
                )
        end as is_credited,
        is_monthly_in_arrears,
        is_superseding,
        is_product_credit_eligible,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        coalesce(is_superseded, false) as is_superseded,
        coalesce(has_valid_contract, false) as has_valid_contract,
        is_contract_in_other_org,

        -- account/opp/quote info
        company_name,
        opportunity_stage,
        opportunity_id,
        original_opportunity_id,
        quote_number,
        quote_status,
        prepaid_contract_ids,
        quote_payment_frequency,
        quote_agreement_term,
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,

        -- product info
        product_first_start_month,
        product_name_sfdc,
        product_category_comp,
        product_code,
        product_credit_type,
        superseding_product_type,
        is_product_sor,
        primary_product_code,

        -- owner info
        crediting_owner_type,
        crediting_owner_subtype,
        case
            when crediting_owner_type = 'CORE' and product_category_comp != 'DEEL_IT'
                then opportunity_owner_id -- all non deel it opps have the owner as the core ae
            when crediting_owner_type = 'CORE' and product_category_comp = 'DEEL_IT'
                then account_owner_id -- all deel it opps have the owner as the specialist ae
            when crediting_owner_type = 'SPECIALIST' and product_category_comp = 'DEEL_IT'
                then opportunity_owner_id -- deel it specialist is the opp owner here
            when crediting_owner_subtype = 'ACCOUNT_OWNER' and product_category_comp = 'GP'
                then global_payroll_account_owner_id
            when crediting_owner_subtype = 'SOLUTIONS_ENGINEER' and product_category_comp = 'GP'
                then global_payroll_solution_engineer_user_id
            when crediting_owner_type = 'SPECIALIST' and product_category_comp in ('PEO', 'US_PAYROLL')
                then peo_solutions_consultant_id
            when crediting_owner_type = 'SPECIALIST' and product_category_comp in ('ENGAGE', 'DEEL_ATS', 'DEEL_WFP', 'DEEL_COMP')
                then opportunity_hr_solutions_consultant_id
        end as crediting_owner_id,

        -- credit info
        round(year_1, 8) as year_1, -- Round to 8 as it's required downstream
        round(year_2, 8) as year_2,
        round(year_3, 8) as year_3,
        round(year_4, 8) as year_4,
        round(year_5, 8) as year_5,
        round(total_commitment_usd, 8) as total_commitment_usd,
        round(prior_commitment_usd, 8) as prior_commitment_usd,
        round(incremental_commitment_usd, 8) as incremental_commitment_usd,
        case
            when crediting_owner_type = 'CORE' and is_credited and is_monthly_in_arrears
                then signed_date
            when crediting_owner_type = 'CORE' and is_credited
                then first_payment_date
            when crediting_owner_type = 'SPECIALIST' and product_category_comp != 'ENGAGE'
                then least_ignore_nulls(signed_date, first_contract_created_date)
            when not is_credited and not is_payment_initiated and has_valid_contract
                then current_date::date
            else coalesce(first_payment_date, signed_date)
        end as crediting_date,
        date_trunc(month, crediting_date) as crediting_month,
        case
            when crediting_date = current_date then dateadd(day, -1, crediting_date)
            else crediting_date
        end as current_date_crediting_date -- this is needed to make sure we have data for the current day. We need the data at the end of each day but for the current day we take the latest snapshot in daily

    from unioned_data

    where crediting_owner_id is not null
)

select * from final
