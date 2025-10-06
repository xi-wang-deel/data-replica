-- int_deel_it_opportunities

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_opportunities as (

    select
        id,
        owner_id,
        account_id,
        created_by_id,
        last_modified_by_id,
        created_at,
        created_date,
        last_modified_at,
        close_date,
        opportunity_name,
        opportunity_type,
        lead_source_category,
        lead_source,
        partner_id,
        partner_name,
        fiscal_period,
        fiscal_quarter,
        fiscal_year,
        stage,
        forecast_category,
        gong_count,
        push_count,
        probability,
        currency,
        amount,
        expected_amount,
        revised_amount,
        revised_expected_amount,
        final_deal_target_amount,
        volume_discount,
        discounting_description,
        is_won,
        won_at,
        is_closed,
        is_deleted,
        is_activity_open,
        is_discovery_completed,
        is_business_stakeholder_requested,
        is_budget_confirmed,
        is_roi_analysis_completed,
        is_deal_spec_confirmed,
        is_custom_discount_approved,
        is_custom_terms_of_service_approved,
        is_credit_request_form_completed,
        is_requires_approval,
        is_pending_approval,
        is_deal_desk_approved,
        is_quote_created,
        is_contract_sent,
        is_signed_contract_uploaded,
        is_org_setup_requested,
        has_opportunity_line_item,
        has_overdue_task,
        is_first_order_date_today,
        was_identified_by_cs,
        was_dont_send_instant_contract,
        was_project_bitepoint,
        was_unbundling_and_purchasing_mvp,
        is_contract_terms_change,
        credit_check_form_link,
        contract_signed_date,
        loss_category,
        loss_category_other,
        loss_reason,
        loss_detail
    from {{ ref('stg_hofy_s3__salesforce_opportunities') }}
    where
        not is_deleted
        and not is_contract_terms_change

),

fx_rate_to_gbp as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'GBP'

),

accounts as (

    select
        id,
        organization_id,
        organization_name,
        company_size_segment,
        industry_l1,
        industry_l1_source
    from {{ ref('int_deel_it_accounts') }}

),

acquisition_channels as (

    select
        opportunity_id,
        customer_acquisition_channel_l1
    from {{ ref('int_deel_it_opportunity_acquisition_channels') }}

),

salesforce_users as (

    select
        id,
        name as hofy_opportunity_owner,
        coalesce(department, 'Not In Salesforce') as hofy_opportunity_owner_department
    from {{ ref('stg_hofy_s3__salesforce_users') }}

),

elapsed_working_days as (

    select
        opportunity_id,
        elapsed_working_days_to_close
    from {{ ref('int_deel_it_opportunities_elapsed_working_days') }}

),

opportunities as (

    select
        raw_opportunities.id,
        raw_opportunities.owner_id,
        salesforce_users.hofy_opportunity_owner,
        salesforce_users.hofy_opportunity_owner_department,
        raw_opportunities.account_id,
        raw_opportunities.created_by_id,
        raw_opportunities.last_modified_by_id,
        raw_opportunities.created_at,
        raw_opportunities.created_date,
        raw_opportunities.last_modified_at,
        raw_opportunities.close_date,
        raw_opportunities.opportunity_name,
        raw_opportunities.opportunity_type,
        raw_opportunities.lead_source_category,
        raw_opportunities.lead_source,
        raw_opportunities.partner_id as referral_partner_account_id,
        coalesce(
            raw_opportunities.partner_name,
            partner_accounts.organization_name
        ) as referral_partner_organization_name,
        case
            when raw_opportunities.account_id = '0018d00000Qv6zOAAR' then 'Deel'
            when raw_opportunities.partner_id = '0018d00000QvgMjAAJ' then 'Deel - Reseller Partner'
            when raw_opportunities.partner_id = '0018d00000Qvg0mAAB' then 'Deel - Referral Partner'
            else 'Not Deel'
        end as deel_customer_type,
        raw_opportunities.fiscal_period,
        raw_opportunities.fiscal_quarter,
        raw_opportunities.fiscal_year,
        raw_opportunities.stage,
        raw_opportunities.forecast_category,
        raw_opportunities.gong_count,
        raw_opportunities.push_count,
        raw_opportunities.probability,
        raw_opportunities.currency,
        raw_opportunities.amount,
        raw_opportunities.expected_amount,
        raw_opportunities.revised_amount,
        raw_opportunities.revised_expected_amount,
        raw_opportunities.final_deal_target_amount,
        fx_rate_to_gbp.rate as exchange_rate_to_gbp,
        coalesce(round(raw_opportunities.final_deal_target_amount * fx_rate_to_gbp.rate, 2), 0) as final_deal_target_amount_gbp,
        raw_opportunities.volume_discount,
        raw_opportunities.discounting_description,
        raw_opportunities.won_at,
        raw_opportunities.is_closed,
        raw_opportunities.is_deleted,
        raw_opportunities.is_activity_open,
        raw_opportunities.is_discovery_completed,
        raw_opportunities.is_business_stakeholder_requested,
        raw_opportunities.is_budget_confirmed,
        raw_opportunities.is_roi_analysis_completed,
        raw_opportunities.is_deal_spec_confirmed,
        raw_opportunities.is_custom_discount_approved,
        raw_opportunities.is_custom_terms_of_service_approved,
        raw_opportunities.is_credit_request_form_completed,
        raw_opportunities.is_requires_approval,
        raw_opportunities.is_pending_approval,
        raw_opportunities.is_deal_desk_approved,
        raw_opportunities.is_quote_created,
        raw_opportunities.is_contract_sent,
        raw_opportunities.is_signed_contract_uploaded,
        raw_opportunities.is_org_setup_requested,
        raw_opportunities.has_opportunity_line_item,
        raw_opportunities.has_overdue_task,
        raw_opportunities.is_first_order_date_today,
        raw_opportunities.was_identified_by_cs,
        raw_opportunities.was_dont_send_instant_contract,
        raw_opportunities.was_project_bitepoint,
        raw_opportunities.was_unbundling_and_purchasing_mvp,
        raw_opportunities.credit_check_form_link,
        accounts.organization_id,
        acquisition_channels.customer_acquisition_channel_l1,
        accounts.company_size_segment,
        accounts.industry_l1,
        accounts.industry_l1_source,
        raw_opportunities.opportunity_type = 'New Customer' as is_sales_qualified_lead,
        case
            when raw_opportunities.is_won = true
                then true
            when
                raw_opportunities.is_won = false
                and raw_opportunities.stage in ('Won', 'Closed Won', 'Signed')
                then true
            else false
        end as is_won,
        coalesce(
            raw_opportunities.opportunity_type != 'Existing Customer'
            and raw_opportunities.stage in ('Won', 'Closed Won', 'Signed'), false
        ) as is_closed_and_won,
        coalesce(
            raw_opportunities.opportunity_type != 'Existing Customer'
            and raw_opportunities.stage = 'Closed Lost', false
        ) as is_closed_and_lost,
        row_number() over (
            partition by accounts.organization_id, raw_opportunities.opportunity_type
            order by raw_opportunities.created_at desc
        ) as idx_org_account_reverse_seq,
        raw_opportunities.contract_signed_date,
        datediff(
            day,
            raw_opportunities.close_date,
            raw_opportunities.created_date
        ) as elapsed_calendar_days_to_close,
        elapsed_working_days.elapsed_working_days_to_close,
        raw_opportunities.loss_category,
        raw_opportunities.loss_category_other,
        raw_opportunities.loss_reason,
        raw_opportunities.loss_detail
    from raw_opportunities
        left join accounts
            on raw_opportunities.account_id = accounts.id
        left join accounts as partner_accounts
            on raw_opportunities.partner_id = partner_accounts.id
        left join acquisition_channels
            on raw_opportunities.id = acquisition_channels.opportunity_id
        left join elapsed_working_days
            on raw_opportunities.id = elapsed_working_days.opportunity_id
        left join fx_rate_to_gbp
            on
                raw_opportunities.close_date = fx_rate_to_gbp.apply_on
                and raw_opportunities.currency = fx_rate_to_gbp.from_currency
        left join salesforce_users
            on raw_opportunities.owner_id = salesforce_users.id

),

final as (

    select
        id,
        owner_id,
        hofy_opportunity_owner,
        hofy_opportunity_owner_department,
        account_id,
        created_by_id,
        last_modified_by_id,
        created_at,
        created_date,
        last_modified_at,
        close_date,
        opportunity_name,
        opportunity_type,
        lead_source_category,
        lead_source,
        referral_partner_account_id,
        referral_partner_organization_name,
        deel_customer_type,
        fiscal_period,
        fiscal_quarter,
        fiscal_year,
        stage,
        forecast_category,
        gong_count,
        push_count,
        probability,
        currency,
        amount,
        expected_amount,
        revised_amount,
        revised_expected_amount,
        final_deal_target_amount,
        exchange_rate_to_gbp,
        final_deal_target_amount_gbp,
        volume_discount,
        discounting_description,
        won_at,
        is_closed,
        is_deleted,
        is_activity_open,
        is_discovery_completed,
        is_business_stakeholder_requested,
        is_budget_confirmed,
        is_roi_analysis_completed,
        is_deal_spec_confirmed,
        is_custom_discount_approved,
        is_custom_terms_of_service_approved,
        is_credit_request_form_completed,
        is_requires_approval,
        is_pending_approval,
        is_deal_desk_approved,
        is_quote_created,
        is_contract_sent,
        is_signed_contract_uploaded,
        is_org_setup_requested,
        has_opportunity_line_item,
        has_overdue_task,
        is_first_order_date_today,
        was_identified_by_cs,
        was_dont_send_instant_contract,
        was_project_bitepoint,
        was_unbundling_and_purchasing_mvp,
        credit_check_form_link,
        organization_id,
        customer_acquisition_channel_l1,
        company_size_segment,
        industry_l1,
        industry_l1_source,
        is_sales_qualified_lead,
        is_won,
        is_closed_and_won,
        is_closed_and_lost,
        idx_org_account_reverse_seq,
        contract_signed_date,
        elapsed_calendar_days_to_close,
        elapsed_working_days_to_close,
        loss_category,
        loss_category_other,
        loss_reason,
        loss_detail
    from opportunities

)

select *
from final
