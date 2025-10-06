-- int_salesforce_opportunities

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
    )
}}

{% set product_codes = ['ic', 'eor', 'gp', 'cor', 'eng', 'mob', 'peo', 'usp', 'it'] %}

with opportunity_line_items as (
    select
        *,
        nullif(primary_product_code, 'no_primary_product_attributed') as primary_product_code_adjusted
    from {{ ref('int_salesforce_opportunity_line_items') }}
),

signed_date_fallback as ( -- Gets the signature date - uses daily snapshots for fallback
    select
        opportunity_id,
        min(partition_date) as signed_date
    from {{ ref('int_salesforce_opportunities_daily') }}
    where deal_room_status = 'WON'
    group by 1
),

dim_date as (
    select * from {{ ref('int_date') }}
),

quotes as (
    select * from {{ ref('stg_salesforce_deel__quotes') }}
),

dealhub_workflows as (
    select * from {{ ref('stg_salesforce_deel__deal_hub_quote_workflows') }}
),

opportunity_owner as (
    select
        user_id,
        name,
        region,
        sub_region,
        segment,
        sub_segment
    from {{ ref('stg_salesforce_deel__users') }}
),

opportunity_line_items_aggregated as ( -- Get line item info. Note - if an opportunity has at least one cross sell product, it will
    -- count as cross-sell
    select
        opportunity_id,
        min(lifecycle_opportunity_line_item_type) as lifecycle_opportunity_type,
        min(opportunity_type_gtm) as opportunity_type_gtm,
        min(first_invoice_date) as first_invoice_date,
        -- Filter out DHR/default value line items for count of products on the opportunity
        count(distinct case
            when primary_product_code not in ('dhr', 'no_primary_product_attributed')
                then primary_product_code
        end) as num_products,
        listagg(distinct primary_product_code_adjusted, ' | ') within group (order by primary_product_code_adjusted) as product_code_list,
        sum(case when lower(product_code) in ('dhr', 'dhr-p') then line_item_quantity end) as dhr_quantity,
        {% for product_code in product_codes %}
            sum(case when primary_product_code = '{{ product_code }}' then line_item_quantity end) as {{ product_code }}_quantity
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunity_line_items
    group by 1
),

opportunities as (
    select
        o.*,
        coalesce(o.expected_mrr > 3000, false) as is_big_deal_size,
        coalesce(olia.opportunity_type_gtm = 'new_logo', false) as is_new_logo,
        coalesce(olia.opportunity_type_gtm = 'cross_sell', false) as is_cross_sell,
        coalesce(olia.opportunity_type_gtm = 'expansion', false) as is_expansion,
        coalesce(olia.gp_quantity > 0, false) as contains_gp,
        case
            when o.is_renewal then o.related_associated_opportunity_id
        end as renewed_opportunity_id
    from {{ ref('stg_salesforce_deel__opportunities') }} as o
        left join opportunity_line_items_aggregated as olia
            on o.opportunity_id = olia.opportunity_id
),

opportunities_quotes as (
    select
        o.* exclude quote_id,
        q.quote_number,
        q.quote_id,
        q.quote_name,
        q.quote_owner_id,
        q.opportunity_id is not null as has_quote,
        q.quote_status,
        q.quote_discount,
        q.tcv_usd,
        q.quote_agreement_term,
        q.quote_agreement_term_years,
        q.discount_justification,
        q.quote_payment_frequency,
        q.quote_payment_term,
        q.quote_created_at,
        q.quote_last_modified_at,
        q.quote_start_date,
        q.quote_end_date,
        case
            when
                q.opportunity_id is not null and o.deal_room_status = 'WON'
                then coalesce(o.order_form_signed_date::date, o.opportunity_close_date)
            when o.stage_name = 'Closed Won' then o.opportunity_close_date
        end as opportunity_won_date,
        case when o.stage_name = 'Closed Lost' then o.opportunity_close_date end as opportunity_lost_date,
        coalesce(opportunity_won_date, opportunity_lost_date) as opportunity_decided_date
    from
        opportunities as o
        left join quotes as q
            on
                o.opportunity_id = q.opportunity_id
                and q.is_syncing
),

opportunity_contact_roles as (
    select distinct opportunity_id from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunity_revenue as (
    select * from {{ ref('int_salesforce_opportunity_revenue') }}
),

opportunity_qualifying_source_category as (
    select * from {{ ref('int_salesforce_opportunity_qualifying_source_category') }}
),

booleans as (
    select true as boolean_value
    union distinct
    select false as boolean_value
),

date_spine as (
    select distinct
        dim_date.date,
        b1.boolean_value as is_big_deal_size,
        b2.boolean_value as is_new_logo,
        b3.boolean_value as is_cross_sell,
        b4.boolean_value as is_expansion,
        b5.boolean_value as contains_gp
    from
        dim_date
        cross join booleans as b1
        cross join booleans as b2
        cross join booleans as b3
        cross join booleans as b4
        cross join booleans as b5
),

sqo_to_closed_won as (
    select
        ds.date as opportunity_decided_date,
        ds.is_big_deal_size,
        ds.is_new_logo,
        ds.is_cross_sell,
        ds.is_expansion,
        ds.contains_gp,
        case when ds.is_big_deal_size then 'Big Deal | ' else 'Small Deal | ' end
        || case
            when ds.is_new_logo then 'New Logo | '
            when ds.is_cross_sell then 'Cross-Sell | '
            when ds.is_expansion then 'Expansion | '
            else 'Other | '
        end
        || case when ds.contains_gp then 'GP' else 'No GP' end as estimated_arr_category,
        sum(orev.pipeline_arr_generated) as sqo_arr,
        sum(orev.closed_won_arr_forecast) as closed_won_arr,
        sum(sqo_arr) over (
            partition by
                ds.is_big_deal_size,
                ds.is_new_logo,
                ds.is_cross_sell,
                ds.is_expansion,
                ds.contains_gp
            order by
                ds.date
            rows between 31 preceding and 1 preceding
        ) as closed_arr_last_month,
        sum(closed_won_arr) over (
            partition by
                ds.is_big_deal_size,
                ds.is_new_logo,
                ds.is_cross_sell,
                ds.is_expansion,
                ds.contains_gp
            order by
                ds.date
            rows between 31 preceding and 1 preceding
        ) as closed_won_arr_last_month,
        1.0 * closed_won_arr_last_month / nullif(closed_arr_last_month, 0) as closed_won_arr_ratio_last_month
    from
        date_spine as ds
        left join opportunities_quotes as oq
            on
                ds.date = oq.opportunity_decided_date
                and ds.is_new_logo = oq.is_new_logo
                and ds.is_cross_sell = oq.is_cross_sell
                and ds.is_expansion = oq.is_expansion
                and ds.is_big_deal_size = oq.is_big_deal_size
                and ds.contains_gp = oq.contains_gp
                and oq.qualifying_source_category not like '%Outbound%'
        left join opportunity_revenue as orev
            on oq.opportunity_id = orev.opportunity_id
    group by all
),

quote_status_changes as (
    select
        quote_id,
        first_value(case when dealhub_workflow_status = 'APPROVED' then dealhub_workflow_status_changed_at end)
            over (partition by quote_id order by dealhub_workflow_status_changed_at) as first_quote_approval_at,
        last_value(case when dealhub_workflow_status = 'APPROVED' then dealhub_workflow_status_changed_at end)
            over (partition by quote_id order by dealhub_workflow_status_changed_at) as last_quote_approval_at,
        first_value(case when dealhub_workflow_status = 'APPROVED' then dealhub_workflow_user_name end)
            over (partition by quote_id order by dealhub_workflow_status_changed_at) as first_quote_approver,
        last_value(case when dealhub_workflow_status = 'APPROVED' then dealhub_workflow_user_name end)
            over (partition by quote_id order by dealhub_workflow_status_changed_at) as last_quote_approver,
        first_value(case when dealhub_workflow_status = 'APPROVED' then dealhub_workflow_reasons end)
            over (partition by quote_id order by dealhub_workflow_status_changed_at) as first_quote_approval_reason,
        last_value(case when dealhub_workflow_status = 'APPROVED' then dealhub_workflow_reasons end)
            over (partition by quote_id order by dealhub_workflow_status_changed_at) as last_quote_approval_reason,
        auto_approver,
        last_value(
            dealhub_workflow_status) over (partition by quote_id order by dealhub_workflow_status_changed_at
        ) as final_quote_approval_status
    from dealhub_workflows
),

quote_approvals as (
    select
        quote_id,
        final_quote_approval_status,
        first_quote_approval_at,
        last_quote_approval_at,
        first_quote_approver,
        last_quote_approver,
        first_quote_approval_reason,
        last_quote_approval_reason,
        max(auto_approver) as auto_approver
    from quote_status_changes
    group by all
),

winn_ai_opportunities as (
    select distinct opp.crm_object_id as opportunity_id
    from {{ ref('int_winn_ai_conversation_crm_objects') }} as opp
        left join {{ ref('int_winn_ai_conversations') }} as c
    where
        opp.crm_object_type = 'opportunity'
        and c.adoption > 0
),

/* order forms */
aggregated_prepaid_billing_invoices as (
    select
        opportunity_id,
        boolor_agg(is_superseding) as is_superseding, -- One Opp cannot create superseding and non-superseding contracts
        not booland_agg(contract_status in ('CANCELLED', 'TERMINATED')) as has_valid_prepaid_billing_client_contract,
        boolor_agg(prepaid_billing_client_contract_id is not null) as has_prepaid_billing_client_contract,
        array_agg(distinct prepaid_billing_client_contract_id) as prepaid_billing_client_contract_ids_array,
        listagg(distinct contract_id_with_status, ', ') within group (order by contract_id_with_status) as prepaid_billing_client_contract_ids,

        array_agg(distinct organization_id) as prepaid_billing_organization_ids_array,
        listagg(distinct organization_id, ', ') within group (order by organization_id) as prepaid_billing_organization_ids,
        max_by(
            organization_id,
            case
                when contract_status not in ('CANCELLED', 'TERMINATED') then total_order_cost + 100000000 -- prioritize valid contracts
                else total_order_cost
            end
        ) as prepaid_billing_organization_id, -- singular organization_id

        max(superseding_sync_reference) as superseded_opportunity_id, -- For now we assume each Opp supersedes over only 1 Opp. TO BE CHANGED

        min(contract_created_at)::date as first_prepaid_billing_client_contract_created_date,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at, null))::timestamp
            as first_prepaid_billing_client_contract_payment_date,

        min(contract_created_at_local)::date as first_prepaid_billing_client_contract_created_date_local,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at_local, null))::date
            as first_prepaid_billing_client_contract_payment_date_local,
        first_prepaid_billing_client_contract_payment_date_local is not null as is_prepaid_billing_client_contract_paid

    from {{ ref('int_prepaid_billing_invoices') }}
    where opportunity_id is not null
    group by all
),

superseded_order_forms as (
    -- list of superseded order forms
    select distinct
        superseding_sync_reference as superseded_opportunity_id,
        true as is_superseded
    from {{ ref('int_prepaid_billing_invoices') }}
    where
        is_superseding
        and contract_status != 'CANCELLED'
        and opportunity_id != superseding_sync_reference
        and opportunity_id is not null
),

won_or_synced_order_forms as (
    select
        oq.opportunity_id,
        oq.renewed_opportunity_id,
        oq.deal_room_status = 'WON'
        or a.first_prepaid_billing_client_contract_created_date_local is not null as is_won_or_prepaid_billing_client_contract_created
    from opportunities_quotes as oq
        left join aggregated_prepaid_billing_invoices as a
            on oq.opportunity_id = a.opportunity_id
    where oq.deal_type = 'Committed'
),

is_won_order_form as (
    -- committed deal type with at least one of the following must be true:
    -- (a) the deal room status is won or has a prepaid billing client contract created
    -- (b) a renewal opportunity referenced this opportunity as its renewed_opportunity_id, and is won or has a prepaid billing client contract created
    select
        opportunity_id,
        exists(
            select 1
            from won_or_synced_order_forms as won_renewals
            where
                won_renewals.is_won_or_prepaid_billing_client_contract_created
                and won_or_synced_order_forms.opportunity_id = won_renewals.renewed_opportunity_id
        ) as is_renewed_order_form,
        is_won_or_prepaid_billing_client_contract_created or is_renewed_order_form as is_won_order_form
    from won_or_synced_order_forms
    where is_won_order_form
),

final as (
    select
        -- IDs
        oq.opportunity_id,
        oq.opportunity_owner_id,
        oq.opportunity_sdr_owner_id,
        oq.opportunity_main_contact_id,
        oq.opportunity_main_poc_contact_id,
        oq.account_id,
        oq.quote_number,
        oq.quote_id,
        oq.quote_owner_id,
        oq.global_payroll_account_owner_id,
        oq.opportunity_hr_solutions_consultant_id,
        oq.global_payroll_solution_engineer_user_id,
        oq.peo_solutions_consultant_id,
        oq.opportunity_mobility_solutions_consultant_id,
        oq.related_associated_opportunity_id,
        oq.renewal_opportunity_id,
        oq.renewed_opportunity_id,
        oqsc.opportunity_main_poc_contact_id_at_sqo,
        oq.aws_offer_id,
        oq.aws_billing_id,
        coalesce(apbi.superseded_opportunity_id, oq.renewed_opportunity_id) as original_opportunity_id,
        apbi.superseded_opportunity_id,
        apbi.prepaid_billing_client_contract_ids_array,
        apbi.prepaid_billing_organization_ids_array,
        apbi.prepaid_billing_organization_id,

        -- Strings
        oq.opportunity_name,
        oq.opportunity_type,
        oq.stage_name,
        oq.stage_name_ordered,
        oo.name as opportunity_owner_name,
        oo.region as opportunity_owner_region,
        oo.sub_region as opportunity_owner_sub_region,
        oo.segment as opportunity_owner_segment,
        oo.sub_segment as opportunity_owner_sub_segment,
        oq.lost_reason,
        oq.lost_sub_reason,
        oq.loss_detail,
        oq.competitor_detail,
        oq.competitor,
        oq.partner_lead_source,
        oq.opportunity_lead_source,
        oq.opportunity_lead_source_category,
        oq.forecasting_category,
        coalesce(olia.product_code_list, 'no_primary_product_attributed') as product_code_list,
        olia.lifecycle_opportunity_type,
        coalesce(olia.opportunity_type_gtm, 'no_products') as opportunity_type_gtm,
        oq.onboarding_journey_types,
        oq.main_value,
        oq.main_challenge,
        oq.qualifying_source_type,
        oqsc.opportunity_created_by_role_group,
        oqsc.marketing_qualified_reason_at_sqo,
        -- historicals prior to 2025-07-01 stamped by salesforce, the ones after 2025-07-01 are stamped by Snowflake
        coalesce(oqsc.qualifying_source_category, 'no_qualifying_source_category_attributed') as qualifying_source_category,
        coalesce(oqsc.horseman, 'no_qualifying_horseman_attributed') as qualifying_horseman,
        coalesce(
            oqsc.solution_consultant_referral_source_category, 'no_solution_consultant_referral_source_attributed'
        ) as solution_consultant_referral_source_category,
        oq.deal_room_status,
        oq.loss_stage,
        oq.missing_product_features,
        oq.missing_product_features_detail,
        oq.ai_notes_closed_lost_reason_category,
        oq.ai_notes_closed_lost_summary,
        oq.ai_notes_competitor,
        oq.ai_notes_pricing_specifics,
        oq.ai_notes_prospects_pain_points,
        oq.ai_notes_existing_systems,
        oq.quote_name,
        oq.quote_status,
        oq.quote_agreement_term,
        oq.discount_justification,
        oq.discount_rationale,
        oq.deal_type,
        oq.quote_payment_frequency,
        oq.quote_payment_term,
        oq.payspace_sale_type,
        oq.discovery_sheet,
        oq.metrics,
        oq.economic_buyer,
        oq.decision_process,
        oq.decision_criteria,
        oq.identify_pain,
        oq.competitor_list_closed_won,
        oq.champion,
        oq.champion_details,
        oq.next_step,
        qa.final_quote_approval_status,
        qa.first_quote_approver,
        qa.last_quote_approver,
        qa.first_quote_approval_reason,
        qa.last_quote_approval_reason,
        qa.auto_approver,
        oq.billing_term,
        oq.closed_won_reason,
        oq.closed_won_details,
        oq.original_order_form_opportunity_ids,
        oq.method_of_booking,
        oq.partnership_sub_type,
        oq.winn_ai_champion,
        oq.winn_ai_economic_buyer,
        oq.benefit_referrals_benefit_category_type,
        oq.aws_offer_status,
        oq.currency_code,
        apbi.prepaid_billing_client_contract_ids,
        apbi.prepaid_billing_organization_ids,
        oq.gp_forecast,
        oq.gp_ae_comments,
        oq.deel_hr_forecast,
        oq.hr_ae_next_steps,
        oq.aligned_page,
        oq.r_r_gp_to_obm_deck,
        oq.map_cp,

        -- Numeric
        olia.num_products,
        olia.eor_quantity,
        olia.ic_quantity,
        olia.it_quantity,
        olia.gp_quantity,
        olia.cor_quantity,
        olia.dhr_quantity,
        olia.eng_quantity,
        olia.mob_quantity,
        olia.peo_quantity,
        olia.usp_quantity,
        oq.expected_mrr,
        oq.quote_agreement_term_years,
        orev.pipeline_arr_generated,
        orev.pipeline_arr_open,
        orev.closed_won_arr_forecast,
        orev.closed_lost_arr_forecast,
        orev.realized_revenue,
        sqo_cw.closed_won_arr_ratio_last_month
        * orev.pipeline_arr_generated as estimated_sqo_arr_forecast,
        sqo_cw.closed_won_arr_ratio_last_month,
        sqo_cw.closed_arr_last_month,
        sqo_cw.closed_won_arr_last_month,
        sqo_cw.estimated_arr_category,
        oq.num_days_since_last_stage_change,
        case
            when oq.stage_name = 'Sales Qualified' then 0.05
            when oq.stage_name = 'Evaluation' then 0.1
            when oq.stage_name = 'Proposal \ Negotiation' then 0.5
            when oq.stage_name = 'Mutual Agreement' then 0.75
            when oq.stage_name = 'Onboarding' then 0.9
            else 0.0
        end as win_probability,
        oq.quote_discount,
        oq.tcv_usd,
        oq.loyalty_credits,
        oq.partner_credits,
        oq.credit_rollover_percent_allowed,
        oq.late_renewal_dd_exception_days,
        oq.auto_renewal_opt_out_days,
        oq.order_form_duration_months,

        -- Booleans
        oq.is_no_show,
        oq.order_form,
        ocr.opportunity_id is not null as is_created_from_prospect,
        oq.superseding_quote = 'Yes' as is_superseding_quote,
        oq.is_upfront_billing_term,
        oq.is_renewal,
        oq.is_sales_led_renewal,
        oq.has_auto_renewal,
        oq.has_opted_out_of_auto_renewal,
        oq.is_from_legal_pad_migration,
        oq.is_credit_rollover_enabled,
        olia.num_products > 1 as is_multi_product,
        iff(olia.dhr_quantity > 0, true, false) as has_dhr,
        oq.has_quote,
        qa.final_quote_approval_status = 'APPROVED' as has_approved_quote,
        datediff(seconds, qa.first_quote_approval_at, qa.last_quote_approval_at) < 60 as has_auto_approved_quote,
        w.opportunity_id is not null as is_winn_ai_opp,
        oqsc.has_mql_to_sqo_within_90d,
        oqsc.has_opportunity_sdr_owner_id_at_sqo,
        oqsc.has_account_csm_manager_at_sqo,
        oqsc.has_sdr_meaningful_connection,
        oq.is_aws_marketplace,
        oq.is_rfp_required,
        sof.is_superseded as is_superseded_order_form, -- TODO: prepaid centric. Should be updated with SFDC fields in a coalesce to include PAYGO order forms.
        apbi.is_superseding as is_superseding_order_form, -- TODO: prepaid centric. Should be updated with SFDC fields in a coalesce to include PAYGO order forms.
        apbi.has_valid_prepaid_billing_client_contract as has_valid_prepaid_billing_client_contract,
        apbi.has_prepaid_billing_client_contract as has_prepaid_billing_client_contract,
        apbi.is_prepaid_billing_client_contract_paid as is_prepaid_billing_client_contract_paid,
        iwof.is_renewed_order_form as is_renewed_order_form,
        iwof.is_won_order_form as is_won_order_form,
        -- valid includes: unsynced completely, or synced with a valid contract
        coalesce(apbi.has_prepaid_billing_client_contract, false) = false
        or coalesce(apbi.has_valid_prepaid_billing_client_contract, false) as is_valid_order_form_today,
        is_valid_order_form_today and current_date between oq.order_form_start_date and oq.order_form_end_date as is_active_order_form,
        is_valid_order_form_today
        and current_date between least_ignore_nulls(oq.order_form_signed_date::date, oq.order_form_start_date) and oq.order_form_end_date
            as is_active_or_signed_order_form,

        -- Dates
        oq.first_demo_date,
        oq.sales_qualified_date,
        oq.opportunity_close_date,
        oq.opportunity_won_date,
        oq.opportunity_lost_date,
        oq.opportunity_decided_date,
        case
            when oq.stage_name = 'Closed Won'
                then oq.opportunity_close_date
        end as closed_won_date,

        olia.first_invoice_date,
        coalesce(oq.order_form_signed_date, sdf.signed_date) as order_form_signed_date,
        oq.medicc_last_updated,
        oq.next_step_date,
        oq.pre_qualification_date,
        oq.evaluation_date,
        oq.proposal_negotiation_date,
        oq.mutual_agreement_date,
        oq.onboarding_date,
        oq.opportunity_go_live_date,
        oq.order_form_start_date,
        oq.order_form_end_date,
        oq.previous_auto_renewal_opt_out_date,
        oq.opted_out_of_auto_renewal_date,
        oq.quote_start_date,
        oq.quote_end_date,
        oqsc.marketing_qualified_date_at_sqo,
        apbi.first_prepaid_billing_client_contract_created_date,
        apbi.first_prepaid_billing_client_contract_payment_date,
        apbi.first_prepaid_billing_client_contract_created_date_local,
        apbi.first_prepaid_billing_client_contract_payment_date_local,

        -- Is Won override
        oq.opportunity_won_date is not null as is_won,

        -- Time in Stage
        datediff(
            day,
            oq.sales_qualified_date,
            coalesce(
                oq.evaluation_date,
                case
                    when oq.stage_name in ('Closed Won', 'Closed Lost')
                        then oq.opportunity_close_date
                end
            )
        ) as days_in_sqo,

        datediff(
            day, oq.evaluation_date,
            coalesce(
                oq.proposal_negotiation_date,
                case
                    when oq.stage_name in ('Closed Won', 'Closed Lost')
                        then oq.opportunity_close_date
                end
            )
        ) as days_in_evaluation,

        datediff(
            day, oq.proposal_negotiation_date,
            coalesce(
                oq.mutual_agreement_date,
                case
                    when oq.stage_name in ('Closed Won', 'Closed Lost')
                        then oq.opportunity_close_date
                end
            )
        ) as days_in_proposal,

        datediff(
            day, oq.mutual_agreement_date,
            coalesce(
                oq.onboarding_date,
                case
                    when oq.stage_name in ('Closed Won', 'Closed Lost')
                        then oq.opportunity_close_date
                end
            )
        ) as days_in_mutual_agreement,

        datediff(
            day, oq.onboarding_date,
            case
                when oq.stage_name in ('Closed Won', 'Closed Lost')
                    then oq.opportunity_close_date
            end
        ) as days_in_onboarding,

        -- Timestamps
        oq.opportunity_created_at,
        oq.quote_created_at,
        oq.quote_last_modified_at,
        qa.first_quote_approval_at,
        qa.last_quote_approval_at

    from opportunities_quotes as oq
        left join opportunity_owner as oo
            on oq.opportunity_owner_id = oo.user_id
        left join opportunity_contact_roles as ocr
            on oq.opportunity_id = ocr.opportunity_id
        left join opportunity_line_items_aggregated as olia
            on oq.opportunity_id = olia.opportunity_id
        left join opportunity_revenue as orev
            on oq.opportunity_id = orev.opportunity_id
        left join opportunity_qualifying_source_category as oqsc
            on oq.opportunity_id = oqsc.opportunity_id
        left join sqo_to_closed_won as sqo_cw
            on
                oq.sales_qualified_date = sqo_cw.opportunity_decided_date
                and oq.is_big_deal_size = sqo_cw.is_big_deal_size
                and oq.is_new_logo = sqo_cw.is_new_logo
                and oq.is_cross_sell = sqo_cw.is_cross_sell
                and oq.is_expansion = sqo_cw.is_expansion
                and oq.contains_gp = sqo_cw.contains_gp
        left join quote_approvals as qa
            on oq.quote_id = qa.quote_id
        left join signed_date_fallback as sdf
            on oq.opportunity_id = sdf.opportunity_id
        left join winn_ai_opportunities as w
            on oq.opportunity_id = w.opportunity_id
        left join superseded_order_forms as sof
            on oq.opportunity_id = sof.superseded_opportunity_id
        left join aggregated_prepaid_billing_invoices as apbi
            on oq.opportunity_id = apbi.opportunity_id
        left join is_won_order_form as iwof
            on oq.opportunity_id = iwof.opportunity_id
)

select * from final
