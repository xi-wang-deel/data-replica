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
        coalesce(opportunity_line_items_aggregated.opportunity_type_gtm = 'new_logo', false) as is_new_logo,
        coalesce(opportunity_line_items_aggregated.opportunity_type_gtm = 'cross_sell', false) as is_cross_sell,
        coalesce(opportunity_line_items_aggregated.opportunity_type_gtm = 'expansion', false) as is_expansion
    from {{ ref('stg_salesforce_deel__opportunities') }} as o
        left join opportunity_line_items_aggregated
            on o.opportunity_id = opportunity_line_items_aggregated.opportunity_id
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
        b4.boolean_value as is_expansion
    from
        dim_date
        cross join booleans as b1
        cross join booleans as b2
        cross join booleans as b3
        cross join booleans as b4
),

sqo_to_closed_won as (
    select
        date_spine.date as opportunity_close_date,
        date_spine.is_big_deal_size,
        date_spine.is_new_logo,
        date_spine.is_cross_sell,
        date_spine.is_expansion,
        sum(opportunity_revenue.pipeline_arr_generated) as sqo_arr,
        sum(opportunity_revenue.closed_won_arr_forecast) as closed_won_arr,
        sum(sqo_arr) over (
            partition by
                date_spine.is_big_deal_size,
                date_spine.is_new_logo,
                date_spine.is_cross_sell,
                date_spine.is_expansion
            order by
                date_spine.date
            rows between 31 preceding and 1 preceding
        ) as sqo_last_month,
        sum(closed_won_arr) over (
            partition by
                date_spine.is_big_deal_size,
                date_spine.is_new_logo,
                date_spine.is_cross_sell,
                date_spine.is_expansion
            order by
                date_spine.date
            rows between 31 preceding and 1 preceding
        ) as closed_won_arr_last_month,
        1.0 * closed_won_arr_last_month / nullif(sqo_last_month, 0) as sqo_closed_won_ratio_last_month
    from
        date_spine
        left join opportunities
            on
                date_spine.date = opportunities.opportunity_close_date
                and date_spine.is_new_logo = opportunities.is_new_logo
                and date_spine.is_cross_sell = opportunities.is_cross_sell
                and date_spine.is_expansion = opportunities.is_expansion
                and date_spine.is_big_deal_size = opportunities.is_big_deal_size
                and opportunities.stage_name in ('Closed Won', 'Closed Lost')
        left join opportunity_revenue
            on opportunities.opportunity_id = opportunity_revenue.opportunity_id
    group by 1, 2, 3, 4, 5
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

final as (
    select
        -- IDs
        opportunities.opportunity_id,
        opportunities.opportunity_owner_id,
        opportunities.opportunity_sdr_owner_id,
        opportunities.opportunity_main_contact_id,
        opportunities.opportunity_main_poc_contact_id,
        opportunities.account_id,
        quotes.quote_number,
        quotes.quote_id,
        quotes.quote_owner_id,
        opportunities.global_payroll_account_owner_id,
        opportunities.opportunity_hr_solutions_consultant_id,
        opportunities.global_payroll_solution_engineer_user_id,
        opportunities.peo_solutions_consultant_id,
        opportunities.opportunity_mobility_solutions_consultant_id,
        opportunities.related_associated_opportunity_id,
        opportunities.renewal_opportunity_id,

        -- Strings
        opportunities.opportunity_name,
        opportunities.opportunity_type,
        opportunities.stage_name,
        opportunities.stage_name_ordered,
        opportunity_owner.region as opportunity_owner_region,
        opportunity_owner.sub_region as opportunity_owner_sub_region,
        opportunity_owner.segment as opportunity_owner_segment,
        opportunity_owner.sub_segment as opportunity_owner_sub_segment,
        opportunities.lost_reason,
        opportunities.lost_sub_reason,
        opportunities.loss_detail,
        opportunities.competitor_detail,
        opportunities.competitor,
        opportunities.partner_lead_source,
        opportunities.opportunity_lead_source,
        opportunities.opportunity_lead_source_category,
        opportunities.forecasting_category,
        coalesce(opportunity_line_items_aggregated.product_code_list, 'no_primary_product_attributed') as product_code_list,
        opportunity_line_items_aggregated.lifecycle_opportunity_type,
        coalesce(opportunity_line_items_aggregated.opportunity_type_gtm, 'no_products') as opportunity_type_gtm,
        opportunities.onboarding_journey_types,
        opportunities.main_value,
        opportunities.main_challenge,
        opportunities.qualifying_source_type,
        -- historicals stamped by salesforce
        opportunity_qualifying_source_category.qualifying_source_category_src as qualifying_source_category,
        opportunity_qualifying_source_category.horseman_src as horseman,
        -- new logic stamped by snowflake
        opportunity_qualifying_source_category.qualifying_source_category_gtm,
        opportunity_qualifying_source_category.horseman_gtm,
        opportunities.qualifying_horseman,
        opportunities.deal_room_status,
        opportunities.loss_stage,
        opportunities.missing_product_features,
        opportunities.missing_product_features_detail,
        opportunities.ai_notes_closed_lost_reason_category,
        opportunities.ai_notes_closed_lost_summary,
        opportunities.ai_notes_competitor,
        opportunities.ai_notes_pricing_specifics,
        opportunities.ai_notes_prospects_pain_points,
        opportunities.ai_notes_existing_systems,
        quotes.quote_status,
        quotes.quote_agreement_term,
        quotes.discount_justification,
        opportunities.discount_rationale,
        opportunities.deal_type,
        quotes.quote_payment_frequency,
        quotes.quote_payment_term,
        opportunities.payspace_sale_type,
        opportunities.discovery_sheet,
        opportunities.metrics,
        opportunities.economic_buyer,
        opportunities.decision_process,
        opportunities.decision_criteria,
        opportunities.identify_pain,
        opportunities.competitor_list_closed_won,
        opportunities.champion,
        opportunities.champion_details,
        opportunities.next_step,
        quote_approvals.final_quote_approval_status,
        quote_approvals.first_quote_approver,
        quote_approvals.last_quote_approver,
        quote_approvals.first_quote_approval_reason,
        quote_approvals.last_quote_approval_reason,
        quote_approvals.auto_approver,
        opportunities.billing_term,
        opportunities.closed_won_reason,
        opportunities.closed_won_details,
        opportunities.original_order_form_opportunity_ids,
        opportunities.method_of_booking,
        opportunities.partnership_sub_type,
        opportunities.winn_ai_champion,
        opportunities.winn_ai_economic_buyer,
        opportunities.benefit_referrals_benefit_category_type,

        -- Numeric
        opportunity_line_items_aggregated.num_products,
        opportunity_line_items_aggregated.eor_quantity,
        opportunity_line_items_aggregated.ic_quantity,
        opportunity_line_items_aggregated.it_quantity,
        opportunity_line_items_aggregated.gp_quantity,
        opportunity_line_items_aggregated.cor_quantity,
        opportunity_line_items_aggregated.dhr_quantity,
        opportunity_line_items_aggregated.eng_quantity,
        opportunity_line_items_aggregated.mob_quantity,
        opportunity_line_items_aggregated.peo_quantity,
        opportunity_line_items_aggregated.usp_quantity,
        opportunities.expected_mrr,
        opportunity_revenue.pipeline_arr_generated,
        opportunity_revenue.pipeline_arr_open,
        opportunity_revenue.closed_won_arr_forecast,
        opportunity_revenue.closed_lost_arr_forecast,
        opportunity_revenue.realized_revenue,
        sqo_to_closed_won.sqo_closed_won_ratio_last_month
        * opportunity_revenue.pipeline_arr_generated as estimated_sqo_arr_forecast,
        sqo_to_closed_won.sqo_closed_won_ratio_last_month,
        opportunities.num_days_since_last_stage_change,
        case
            when opportunities.stage_name = 'Sales Qualified' then 0.05
            when opportunities.stage_name = 'Evaluation' then 0.1
            when opportunities.stage_name = 'Proposal \ Negotiation' then 0.5
            when opportunities.stage_name = 'Mutual Agreement' then 0.75
            when opportunities.stage_name = 'Onboarding' then 0.9
            else 0.0
        end as win_probability,
        quotes.quote_discount,
        quotes.tcv_usd,
        opportunities.loyalty_credits,
        opportunities.partner_credits,
        opportunities.credit_rollover_percent_allowed,
        opportunities.late_renewal_dd_exception_days,
        opportunities.auto_renewal_opt_out_days,
        opportunities.order_form_duration_months,

        -- Booleans
        opportunities.is_no_show,
        opportunities.order_form,
        opportunity_contact_roles.opportunity_id is not null as is_created_from_prospect,
        opportunities.superseding_quote = 'Yes' as is_superseding_quote,
        opportunities.is_upfront_billing_term,
        opportunities.is_renewal,
        opportunities.is_sales_led_renewal,
        opportunities.has_auto_renewal,
        opportunities.has_opted_out_of_auto_renewal,
        opportunities.is_from_legal_pad_migration,
        opportunities.is_credit_rollover_enabled,
        opportunity_line_items_aggregated.num_products > 1 as is_multi_product,
        iff(opportunity_line_items_aggregated.dhr_quantity > 0, true, false) as has_dhr,
        quotes.opportunity_id is not null as has_quote,
        quote_approvals.final_quote_approval_status = 'APPROVED' as has_approved_quote,
        datediff(seconds, quote_approvals.first_quote_approval_at, quote_approvals.last_quote_approval_at) < 60 as has_auto_approved_quote,
        quotes.is_syncing as has_syncing_quote,
        w.opportunity_id is not null as is_winn_ai_opp,

        -- Dates
        opportunities.first_demo_date,
        opportunities.sales_qualified_date,
        opportunities.opportunity_close_date,
        case
            when
                has_quote and opportunities.deal_room_status = 'WON'
                then coalesce(opportunities.order_form_signed_date::date, opportunities.opportunity_close_date)
            when opportunities.stage_name = 'Closed Won' then opportunities.opportunity_close_date
        end as opportunity_won_date,
        case when opportunities.stage_name = 'Closed Lost' then opportunities.opportunity_close_date end as opportunity_lost_date,
        coalesce(opportunity_won_date, opportunity_lost_date) as opportunity_decided_date,
        case
            when opportunities.stage_name = 'Closed Won'
                then opportunities.opportunity_close_date
        end as closed_won_date,

        opportunity_line_items_aggregated.first_invoice_date,
        coalesce(opportunities.order_form_signed_date, signed_date_fallback.signed_date) as order_form_signed_date,
        opportunities.medicc_last_updated,
        opportunities.next_step_date,
        opportunities.pre_qualification_date,
        opportunities.evaluation_date,
        opportunities.proposal_negotiation_date,
        opportunities.mutual_agreement_date,
        opportunities.onboarding_date,
        opportunities.opportunity_go_live_date,
        opportunities.order_form_start_date,
        opportunities.order_form_end_date,
        opportunities.previous_auto_renewal_opt_out_date,
        opportunities.opted_out_of_auto_renewal_date,
        quotes.quote_start_date,
        quotes.quote_end_date,

        -- Is Won override
        opportunity_won_date is not null as is_won,

        -- Time in Stage
        datediff(
            day,
            opportunities.sales_qualified_date,
            coalesce(
                opportunities.evaluation_date,
                case
                    when opportunities.stage_name in ('Closed Won', 'Closed Lost')
                        then opportunities.opportunity_close_date
                end
            )
        ) as days_in_sqo,

        datediff(
            day, opportunities.evaluation_date,
            coalesce(
                opportunities.proposal_negotiation_date,
                case
                    when opportunities.stage_name in ('Closed Won', 'Closed Lost')
                        then opportunities.opportunity_close_date
                end
            )
        ) as days_in_evaluation,

        datediff(
            day, opportunities.proposal_negotiation_date,
            coalesce(
                opportunities.mutual_agreement_date,
                case
                    when opportunities.stage_name in ('Closed Won', 'Closed Lost')
                        then opportunities.opportunity_close_date
                end
            )
        ) as days_in_proposal,

        datediff(
            day, opportunities.mutual_agreement_date,
            coalesce(
                opportunities.onboarding_date,
                case
                    when opportunities.stage_name in ('Closed Won', 'Closed Lost')
                        then opportunities.opportunity_close_date
                end
            )
        ) as days_in_mutual_agreement,

        datediff(
            day, opportunities.onboarding_date,
            case
                when opportunities.stage_name in ('Closed Won', 'Closed Lost')
                    then opportunities.opportunity_close_date
            end
        ) as days_in_onboarding,

        -- Timestamps
        opportunities.opportunity_created_at,
        quotes.quote_created_at,
        quotes.quote_last_modified_at,
        quote_approvals.first_quote_approval_at,
        quote_approvals.last_quote_approval_at

    from opportunities
        left join opportunity_owner
            on opportunities.opportunity_owner_id = opportunity_owner.user_id
        left join opportunity_contact_roles
            on opportunities.opportunity_id = opportunity_contact_roles.opportunity_id
        left join opportunity_line_items_aggregated
            on opportunities.opportunity_id = opportunity_line_items_aggregated.opportunity_id
        left join opportunity_revenue
            on opportunities.opportunity_id = opportunity_revenue.opportunity_id
        left join opportunity_qualifying_source_category
            on opportunities.opportunity_id = opportunity_qualifying_source_category.opportunity_id
        left join sqo_to_closed_won
            on
                opportunities.sales_qualified_date = sqo_to_closed_won.opportunity_close_date
                and opportunities.is_big_deal_size = sqo_to_closed_won.is_big_deal_size
                and opportunities.is_new_logo = sqo_to_closed_won.is_new_logo
                and opportunities.is_cross_sell = sqo_to_closed_won.is_cross_sell
                and opportunities.is_expansion = sqo_to_closed_won.is_expansion
        left join quotes
            on
                opportunities.opportunity_id = quotes.opportunity_id
                and quotes.is_syncing
        left join quote_approvals
            on quotes.quote_id = quote_approvals.quote_id
        left join signed_date_fallback
            on opportunities.opportunity_id = signed_date_fallback.opportunity_id
        left join winn_ai_opportunities as w
            on opportunities.opportunity_id = w.opportunity_id
)

select * from final
