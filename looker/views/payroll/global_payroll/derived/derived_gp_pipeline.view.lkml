view: derived_gp_pipeline {
  derived_table: {
    sql:
    with
        dim_organization as (
            select
                *
            from
                analytics.core.dim_organization
            where
                total_contracts_ever > 0 -- in bi show only organizations with at least 1 contract or sf account
                or account_id is not null
                or is_deel_it_enabled -- historic hofy customers won't have contracts but still have revenue
        ),
        median_gp_price_per_country as (
            select
                line_item_country_name,
                median (net_price) as median_net_price
            from
                analytics.salesforce.salesforce_opportunity_line_items as soli
                left join analytics.salesforce.salesforce_opportunities as so on soli.opportunity_id = so.opportunity_id
            where
                (
                    soli.order_form_year is null
                    or soli.order_form_year = 'Year 1'
                )
                and soli.product_name = 'GP Payroll Employee Fee'
                and so.opportunity_close_date >= dateadd ('month', -3, date_trunc ('month', current_date()))
                and so.opportunity_close_date < dateadd ('month', 1, date_trunc ('month', current_date()))
                and so.stage_name = 'Closed Won'
            group by all
        ),
        active_contracts_month as (
            select
                fgea.payroll_legal_entity_id as entity_id,
                fgea.organization_id,
                dc.name as country_name,
                dge.country_code,
                dge.has_embedded_payroll_enabled,
                dge.is_soft_gp_enabled,
                fat.is_pay_group,
                fpc.experience_type,
                count(
                    distinct case
                        when not fgea.is_parallel_payroll then fgea.contract_oid
                    end
                ) as num_active_contracts,
                count(
                    distinct case
                        when fgea.is_parallel_payroll then fgea.contract_oid
                    end
                ) as num_active_contracts_parallel
            from
                analytics.payroll.fact_gp_employments_activity as fgea
                left join analytics.payroll.dim_gp_entities as dge on fgea.payroll_legal_entity_id = dge.payroll_legal_entity_id
                left join analytics.payroll.fact_payroll_cycles as fpc on fgea.payroll_event_id = fpc.payroll_event_id
                left join analytics.platform.fact_admin_tags as fat on fgea.organization_id = fat.organization_id
                left join analytics.utils.dim_country as dc on dge.country_code = dc.alpha_2
            where
                fgea.activity_date >= date_trunc ('month', current_date())
                and fgea.activity_date < dateadd ('month', 1, date_trunc ('month', current_date()))
            group by all
        ),
        salesforce_opportunity_line_items as (
            select
                so.account_id,
                sa.organization_id,
                sa.account_name,
                do.company_segment,
                soli.opportunity_id,
                so.opportunity_name,
                soli.product_name,
                so.product_code_list,
                soli.line_item_country_name as country_name,
                dc.alpha_2 as country_code,
                dc.deel_region as line_item_region,
                so.opportunity_type,
                so.stage_name,
                su1.name,
                su2.segment,
                so.num_days_since_last_stage_change,
                soli.line_item_created_at,
                so.opportunity_close_date,
                so.first_invoice_date,
                soli.order_form_start_date,
                soli.order_form_year,
                mgppc.median_net_price,
                sum(
                    coalesce(
                        soli.line_item_quantity_first_pay_cycle,
                        soli.line_item_quantity,
                        0
                    )
                ) as coalesced_line_item_quantity
            from
                analytics.salesforce.salesforce_opportunity_line_items as soli
                left join median_gp_price_per_country as mgppc on soli.line_item_country_name = mgppc.line_item_country_name
                left join analytics.salesforce.salesforce_opportunities as so on soli.opportunity_id = so.opportunity_id
                left join analytics.salesforce.salesforce_accounts as sa on so.account_id = sa.account_id
                left join dim_organization as do on sa.organization_id = do.organization_id
                left join analytics.salesforce.salesforce_users as su1 on sa.account_owner_id_current = su1.user_id
                left join analytics.salesforce.salesforce_users as su2 on so.opportunity_owner_id = su2.user_id
                left join analytics.utils.dim_country as dc on soli.line_item_country_name = dc.name
            group by all
        ),
        cs_onboarding as (
            select
                co.organization_id,
                co.sf_account_id,
                co.sf_opportunity_id,
                co.success_plan_name,
                co.success_plan_url,
                co.success_plan_type,
                co.success_plan_country as country_name,
                dc.alpha_2 as country_code,
                co.entity_id,
                co.owner_name,
                co.success_plan_status,
                co.planned_go_live_date,
                co.actual_go_live_date,
                sum(co.employees_onboarded) as employees_onboarded
            from
                analytics.customer_success.cs_onboarding as co
                left join analytics.utils.dim_country as dc on co.success_plan_country = dc.name
            group by all
        ),
        soli_with_estimates as (
            select
                *,
                case
                    when stage_name in (
                        'Pre-Qualification',
                        'Sales Qualified',
                        'Evaluation'
                    ) then 'Early Sales Pipeline'
                    when stage_name in ('Proposal \\ Negotiation', 'Mutual Agreement') then 'Late Sales Pipeline'
                    when stage_name in ('Onboarding', 'Closed Won') then 'Signed'
                    else null
                end as pipeline_class,
                case
                    when stage_name in ('Closed Won', 'Onboarding') then false
                    when num_days_since_last_stage_change > 60 * 2 then true
                    else false
                end as is_stale_opportunity,
                coalesce(order_form_start_date, opportunity_close_date) as start_date_vF,
                case
                    when opportunity_type = 'New Business' then dateadd (
                        'day',
                        60 + 60 - num_days_since_last_stage_change,
                        current_date()
                    )
                    else dateadd (
                        'day',
                        30 + 60 - num_days_since_last_stage_change,
                        current_date()
                    )
                end as start_date_estimated,
                case
                    when start_date_estimated is not null
                    and start_date_vF < start_date_estimated then start_date_estimated
                    else start_date_vF
                end as adjusted_start_date_vF,
                case
                    when datediff ('day', current_date(), adjusted_start_date_vF) > 0
                    and datediff ('day', current_date(), adjusted_start_date_vF) <= 60
                    and stage_name not in ('Closed Won', 'Onboarding') then true
                    else false
                end as is_unrealistic_start_date_vF,
                case
                    when pipeline_class = 'Early Sales Pipeline'
                    and datediff ('month', current_date(), adjusted_start_date_vF) <= 4 then dateadd ('day', 120, current_date())
                    when pipeline_class = 'Late Sales Pipeline'
                    and datediff ('month', current_date(), adjusted_start_date_vF) <= 3 then dateadd ('day', 90, current_date())
                    when pipeline_class = 'Signed'
                    and datediff ('month', current_date(), adjusted_start_date_vF) <= 2 then dateadd ('day', 60, current_date())
                    else adjusted_start_date_vF
                end as adjusted_start_date_estimated
            from
                salesforce_opportunity_line_items
        )
    select
        coalesce(soli.account_id, co.sf_account_id) as account_id,
        coalesce(soli.organization_id, co.organization_id, acm.organization_id) as organization_id,
        soli.account_name,
        soli.company_segment,
        soli.opportunity_id,
        soli.opportunity_name,
        soli.product_name,
        soli.product_code_list,
        coalesce(soli.country_name, co.country_name, acm.country_name) as country_name,
        coalesce(soli.country_code, co.country_code, acm.country_code) as country_code,
        soli.line_item_region,
        soli.opportunity_type,
        soli.stage_name,
        soli.name,
        soli.segment,
        co.success_plan_name,
        co.success_plan_url,
        co.success_plan_type,
        coalesce(co.entity_id, co.entity_id, acm.entity_id) as entity_id,
        co.owner_name,
        co.success_plan_status,
        soli.num_days_since_last_stage_change,
        soli.line_item_created_at,
        soli.opportunity_close_date,
        soli.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        co.planned_go_live_date,
        co.actual_go_live_date,
        soli.coalesced_line_item_quantity,
        co.employees_onboarded,
        acm.has_embedded_payroll_enabled,
        acm.is_soft_gp_enabled,
        acm.is_pay_group,
        acm.experience_type,
        acm.num_active_contracts,
        acm.num_active_contracts_parallel,
        soli.median_net_price,
        soli.pipeline_class,
        soli.is_stale_opportunity,
        soli.start_date_vF,
        soli.adjusted_start_date_vF,
        soli.is_unrealistic_start_date_vF,
        soli.start_date_estimated,
        soli.adjusted_start_date_estimated,
        case
            when co.actual_go_live_date is null then co.planned_go_live_date
            else co.actual_go_live_date
        end as go_live_date_onboarding,
        case
            when not soli.is_stale_opportunity
            and co.employees_onboarded is null
            and (
                opportunity_type = 'Existing Business'
                or (
                    acm.num_active_contracts is null
                    and acm.num_active_contracts_parallel is null
                )
            ) then soli.coalesced_line_item_quantity
            else 0
        end as quantity_vF_sales,
        case
            when opportunity_type = 'Existing Business'
            or (
                acm.num_active_contracts is null
                and acm.num_active_contracts_parallel is null
            ) then co.employees_onboarded
            else 0
        end as quantity_vF_onboarding,
        quantity_vF_sales * 1 as adjusted_quantity_vF_sales,
        adjusted_quantity_vF_sales * median_net_price as mrr_sales,
        quantity_vF_onboarding * median_net_price as mrr_onboarding,
        coalesce(mrr_sales, 0) + coalesce(mrr_onboarding, 0) as mrr_total
    from
        soli_with_estimates as soli
        full join cs_onboarding as co on soli.opportunity_id = co.sf_opportunity_id
        and soli.country_name = co.country_name
        full join active_contracts_month as acm on soli.organization_id = acm.organization_id
        and co.country_code = acm.country_code
        left join dim_organization as do on soli.organization_id = do.organization_id
    group by all ;;
  }

  dimension: account_id {
    group_label: "Salesforce Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: organization_id {
    group_label: "Organizations"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: account_name {
    group_label: "Salesforce Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ account_id }}/view"
    }
  }

  dimension: company_segment {
    group_label: "Organizations"
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: opportunity_id {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_name {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ opportunity_id }}/view"
    }
  }

  dimension: product_name {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

  dimension: product_code_list {
    group_label: "Salesforce Opportunities"
    case_sensitive: no
    type: string
    sql: ${TABLE}."PRODUCT_CODE_LIST" ;;
    description: "List of products that are related to opportunity"
  }

  dimension: country_name {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."COUNTRY_NAME" ;;
  }

  dimension: country_code {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: line_item_region {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."LINE_ITEM_REGION" ;;
  }

  dimension: opportunity_type {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: stage_name {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: account_owner_name {
    group_label: "Salesforce Accounts"
    type: string
    # label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Name"
    sql: ${TABLE}."NAME" ;;
  }

  dimension: account_owner_segment {
    group_label: "Salesforce Accounts"
    type: string
    sql: ${TABLE}."SEGMENT" ;;
    # alias: [account_owner.segment_clean]
  }

  dimension: success_plan_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_name ;;
    link: {
      label: "View Success Plan in Gainsight"
      url: "{{ success_plan_url }}"
    }
    description: "Name of the success plan in Gainsight"
    # drill_fields: [detail*]
  }

  dimension: success_plan_url {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_URL" ;;
    description: "Link to Success Plan"
  }

  dimension: success_plan_type {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_TYPE" ;;
    description: "Value selected for the Success Plan type"
  }

  dimension: entity_id {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}."ENTITY_ID" ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: obm {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}."OWNER_NAME" ;;
    description: "Success plan owner name"
  }

  dimension: success_plan_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_STATUS" ;;
    description: "Value selected for the Success Plan status"
  }

  dimension: num_days_since_last_stage_change {
    group_label: "Salesforce Timings"
    type: number
    label: "# Days Since Last Stage Change"
    sql: ${TABLE}."NUM_DAYS_SINCE_LAST_STAGE_CHANGE" ;;
    description: "Number of days the opportunity has been in the current stage"
  }

  dimension_group: line_item_created {
    group_label: "Salesforce Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LINE_ITEM_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opportunity_close {
    group_label: "Salesforce Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OPPORTUNITY_CLOSE_DATE" ;;
  }

  dimension_group: first_invoice {
    group_label: "Salesforce Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_INVOICE_DATE" ;;
    description: "Date of the opportunity's first invoice, according to Salesforce"
  }

  dimension_group: order_form_start {
    group_label: "Salesforce Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ORDER_FORM_START_DATE" ;;
    description: "Start date for the order form"
  }

  dimension: order_form_year{
    group_label: "Salesforce Timings"
    type: string
    sql: ${TABLE}."ORDER_FORM_YEAR" ;;
    description: "Year of the current line item on the order form"
  }

  dimension: initial_expected_go_live_date {
    group_label: "Success Plan Timings"
    type: date
    sql: ${TABLE}."PLANNED_GO_LIVE_DATE" ;;
    description: "Planned go live date of success plan"
  }

  dimension: current_expected_go_live_date {
    group_label: "Success Plan Timings"
    type: date
    sql: ${TABLE}."ACTUAL_GO_LIVE_DATE" ;;
    description: "Actual go live date of success plan"
  }

  dimension: coalesced_line_item_quantity {
    group_label: "Salesforce Opportunities"
    type: number
    sql: ${TABLE}."COALESCED_LINE_ITEM_QUANTITY" ;;
    description: "Coalesced count of sales"
  }

  dimension: employees_onboarded {
    group_label: "Success Plan Dimensions"
    type: number
    sql: ${TABLE}."EMPLOYEES_ONBOARDED" ;;
    description: "Number of employees onboarded in project"
  }

  dimension: has_embedded_payroll_enabled {
    group_label: "Activity information"
    type: yesno
    sql: ${TABLE}."HAS_EMBEDDED_PAYROLL_ENABLED" ;;
  }

  dimension: is_soft_gp_enabled{
    group_label: "Activity information"
    type: yesno
    sql: ${TABLE}."IS_SOFT_GP_ENABLED" ;;
    description: "Boolean flag to identify if the entity enabled Deel Payroll Connect that allows to use of an external payroll provider to manage payroll"
  }

  dimension: is_pay_group {
    group_label: "Activity information"
    type: yesno
    sql: ${TABLE}."IS_PAY_GROUP" ;;
    description: "Identifies organizations with paygroup tags ('paygroup', 'pay group customer')"
  }

  dimension: experience_type {
    group_label: "Activity information"
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
    description: "Identifies the type of experience (GP or EOR) these settings refer to"
  }

  dimension: num_active_contracts {
    group_label: "Activity information"
    type: number
    sql: ${TABLE}."NUM_ACTIVE_CONTRACTS" ;;
    description: "Number of employees on Deel Admin for org/country"
  }

  dimension: num_active_contracts_parallel {
    group_label: "Activity information"
    type: number
    sql: ${TABLE}."NUM_ACTIVE_CONTRACTS_PARALLEL" ;;
    description: "Number of employees on Deel Admin for org/country that are parallel"
  }

  dimension: median_net_price {
    group_label: "Salesforce Opportunities"
    type: number
    sql: ${TABLE}."MEDIAN_NET_PRICE" ;;
    value_format_name: usd
    description: "Median price per GP for country"
  }

  dimension: pipeline_class {
    group_label: "Salesforce Opportunities"
    type: string
    sql: ${TABLE}."PIPELINE_CLASS" ;;
  }

  dimension: is_stale_opportunity {
    # update with actual onboarding time values
    group_label: "Salesforce Opportunities"
    type: yesno
    sql: ${TABLE}."IS_STALE_OPPORTUNITY" ;;
  }

  dimension: quantity_vF_sales {
    group_label: "Estimated Quantities"
    type: number
    sql: ${TABLE}."QUANTITY_VF_SALES" ;;
  }

  dimension: quantity_vF_onboarding {
    group_label: "Estimated Quantities"
    type: number
    sql: ${TABLE}."QUANTITY_VF_ONBOARDING" ;;
  }

  dimension: adjusted_quantity_vF_sales {
    # update with actual; win rates
    group_label: "Estimated Quantities"
    type: number
    sql: ${TABLE}."ADJUSTED_QUANTITY_VF_SALES" ;;
  }

  dimension: mrr_sales {
    group_label: "Estimated MRR"
    type: number
    sql: ${TABLE}."MRR_SALES" ;;
  }

  dimension: mrr_onboarding {
    group_label: "Estimated MRR"
    type: number
    sql: ${TABLE}."MRR_ONBOARDING" ;;
  }

  dimension: mrr_total {
    group_label: "Estimated MRR"
    type: number
    sql: ${TABLE}."MRR_TOTAL" ;;
  }

  dimension_group: start_date_vF {
    group_label: "Estimated Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_DATE_VF" ;;
  }

  dimension_group: start_date_estimated {
    # update with actual estimated date per stage
    group_label: "Estimated Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_DATE_ESTIMATED" ;;
  }

  dimension_group: adjusted_start_date_vF {
    group_label: "Estimated Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ADJUSTED_START_DATE_VF" ;;
  }

  dimension: is_unrealistic_start_date_vF {
    group_label: "Estimated Timings"
    type: yesno
    sql: ${TABLE}."IS_UNREALISTIC_START_DATE_VF" ;;
  }

  dimension_group: adjusted_start_date_estimated {
    group_label: "Estimated Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ADJUSTED_START_DATE_ESTIMATED" ;;
  }

  dimension_group: go_live_date_onboarding {
    group_label: "Estimated Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."GO_LIVE_DATE_ONBOARDING" ;;
  }

  measure: sum_mrr_total {
    group_label: "Estimated MRR"
    type: sum
    sql: ${mrr_total} ;;
  }

  measure: sum_active_contracts {
    group_label: "Estimated Quantities"
    type: sum
    sql: ${num_active_contracts} ;;
  }

  measure: sum_coalesced_line_item_quantity {
    group_label: "Salesforce Opportunities"
    type: sum
    sql: ${coalesced_line_item_quantity} ;;
  }

  measure: sum_employees_onboarded {
    group_label: "Success Plan Dimensions"
    type: sum
    sql: ${employees_onboarded} ;;
  }

  measure: sum_active_contracts_parallel {
    group_label: "Estimated Quantities"
    type: sum
    sql: ${num_active_contracts_parallel} ;;
  }

  measure: sum_quantity_vF_sales {
    group_label: "Estimated Quantities"
    type: sum
    sql: ${quantity_vF_sales} ;;
  }

  measure: sum_adjusted_quantity_vF_sales {
    group_label: "Estimated Quantities"
    type: sum
    sql: ${adjusted_quantity_vF_sales} ;;
  }

  measure: sum_quantity_vF_onboarding {
    group_label: "Estimated Quantities"
    type: sum
    sql: ${quantity_vF_onboarding} ;;
  }
}
