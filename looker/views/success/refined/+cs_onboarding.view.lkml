include: "../base/cs_onboarding.view.lkml"

view:  +cs_onboarding {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

  set: organization_detail {
    fields: [
      organization_id,
      dim_organization.company_name,
      dim_organization.account_owner,
      obm,
      count_success_plan,
      sum_initial_mrr_obm
    ]
  }

  set: success_plan_detail {
    fields: [
      success_plan_id,
      success_plan_name,
      obm,
      success_plan_type,
      organization_id,
      dim_organization.company_name,
      dim_organization.account_name,
      is_high_potential_account,
      closed_month,
      avg_days_onboarding_closure,
      sum_initial_mrr_obm,
      sum_obm_expected_first_paycycle_quantity
    ]
  }

  set: success_plan_detail_v2 {
    fields: [
      organization_id,
      dim_organization.company_name,
      success_plan_id,
      success_plan_name,
      obm,
      success_plan_type,
      expected_first_payroll_start_date,
      current_expected_go_live_date,
      latest_commitment_month,
      actual_go_live_date,
      is_completed_on_time,
      is_completed_on_time_excluding_delays,
      is_commitment_delivery,
      avg_days_onboarding_closure,
      sum_initial_mrr_obm,
      sum_obm_expected_first_paycycle_quantity
    ]
  }

  set: success_plan_detail_v3 {
    fields: [
      salesforce_opportunities.order_form_signed_date,
      cs_onboarding.created_date,
      cs_onboarding.organization_id,
      cs_onboarding.success_plan_id,
      dim_organization.company_name,
      dim_organization.account_owner,
      cs_onboarding.obm,
      cs_onboarding.success_plan_name,
      cs_onboarding.success_plan_type,
      cs_onboarding.product,
      cs_onboarding.days_obm_assigned_to_first_status_movement,
      cs_onboarding.sales_expected_go_live_date,
      cs_onboarding.current_expected_go_live_date,
      cs_onboarding.target_go_live_date,
      cs_onboarding.days_onboarding_extended,
      cs_onboarding.actual_go_live_date,
      cs_onboarding.days_onboarding_delay_sales,
      cs_onboarding.days_onboarding_delay_current,
      cs_onboarding.is_client_delay,
      cs_onboarding.current_onboarding_timeline_update_type,
      cs_onboarding.current_onboarding_delay_reason,
      cs_onboarding.current_notes_plain_text
    ]
  }

  set: extended_success_plan_detail {
    fields: [
      cs_onboarding.organization_id,
      dim_organization.company_name,
      cs_onboarding.success_plan_id,
      cs_onboarding.obm,
      cs_onboarding.success_plan_name,
      cs_onboarding.success_plan_type,
      cs_onboarding.sales_expected_go_live_date,
      cs_onboarding.current_expected_go_live_date,
      cs_onboarding.avg_days_onboarding_closure,
      cs_onboarding.sum_initial_mrr_obm,
      cs_onboarding.sum_obm_expected_first_paycycle_quantity
    ]
  }

#}

##################
#----MEASURES----#
##################

#{

  ### General ###
  measure: count_organizations {
    group_label: "General Metrics"
    label: "Count Organizations"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count distinct organizations"
    value_format_name: decimal_0
    drill_fields: [organization_detail*]
  }

  measure: count_success_plan {
    group_label: "General Metrics"
    label: "Count SPs"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans"
    value_format_name: decimal_0
    drill_fields: [success_plan_detail_v3*]
  }

  measure: count_success_plan_excluding_client_delays {
    group_label: "General Metrics"
    label: "Count SPs exc. Client Delays"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    filters: [gainsight_activity_timeline.is_client_readiness_delay: "No"]
    description: "Count distinct success plans that are not affected by client delays."
    value_format_name: decimal_0
    drill_fields: [success_plan_detail_v3*]
  }

  ### Onboarding ###
  measure: avg_days_obm_assigned_to_first_status_movement {
    group_label: "Onboarding Metrics"
    label: "AVG Days OBM Assigned to First Status Movement"
    type: average
    sql: ${TABLE}.days_obm_assigned_to_first_status_movement ;;
    description: "Average number of days between Created Date and First Status Movement Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_obm_assigned_to_in_progress {
    group_label: "Onboarding Metrics"
    label: "AVG Days OBM Assigned to In Progress"
    type: average
    sql: ${TABLE}.days_obm_assigned_to_in_progress ;;
    description: "Average number of days between Created Date and Active Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_extended {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Extended"
    type: average
    sql: ${TABLE}.days_onboarding_extended ;;
    description: "Average number of days between Sales Expected Go-Live Date and Current Expected Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_extended_only_extended {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Extended (only extended)"
    type: average
    sql: ${TABLE}.days_onboarding_extended ;;
    filters: [is_onboarding_extended: "Yes"]
    description: "Average number of days between Sales Expected Go-Live Date and Current Expected Go-Live Date. Taking into account only extended SPs."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_closure {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Closure"
    type: average
    sql: ${TABLE}.days_onboarding_closure ;;
    description: "Average number of days between Active Date and Closed Date for a CS Success Plan Onboarding."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_completion {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Completion"
    type: average
    sql: ${TABLE}.days_onboarding_completion ;;
    description: "Average number of days between Active Date and Actual Go-Live Date Corrected for a CS Success Plan Onboarding."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_sales {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay (Sales)"
    type: average
    sql: ${TABLE}.days_onboarding_delay_sales ;;
    description: "Average number of delayed days (based on Sales Expected Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_sales_only_delayed {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay (Sales, only delayed)"
    type: average
    sql: ${TABLE}.days_onboarding_delay_sales ;;
    filters: [is_onboarding_delayed_sales: "Yes"]
    description: "Average number of delayed days (based on Sales Expected Go-Live Date). Taking into account only delayed SPs."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_current {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay (Current)"
    type: average
    sql: ${TABLE}.days_onboarding_delay_current ;;
    description: "Average number of delayed days (based on Current Expected Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_current_only_delayed {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay (Current, only delayed)"
    type: average
    sql: ${TABLE}.days_onboarding_delay_current ;;
    filters: [is_onboarding_delayed_current: "Yes"]
    description: "Average number of delayed days (based on Current Expected Go-Live Date). Taking into account only delayed SPs."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_target {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay (Target)"
    type: average
    sql: ${TABLE}.days_onboarding_delay_target ;;
    description: "Average number of delayed days (based on Target Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_target_only_delayed {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay (Target, only delayed)"
    type: average
    sql: ${TABLE}.days_onboarding_delay_target ;;
    filters: [is_onboarding_delayed_target: "Yes"]
    description: "Average number of delayed days (based on Target Go-Live Date). Taking into account only delayed SPs."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: count_success_plan_extended {
    group_label: "Onboarding Metrics"
    label: "Count SPs Extended"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct success plans where Current Expected Go-Live Date is greater than Sales Expected Go-Live Date."
    filters: [is_onboarding_extended: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_extended {
    group_label: "Onboarding Metrics"
    label: "% SPs Extended"
    type: number
    sql: ${count_success_plan_extended} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans that are extended (Current Expected Go-Live Date > Sales Expected Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_completed {
    group_label: "Onboarding Metrics"
    label: "Count SPs Completed"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct success plans where an Actual Go-Live Date Corrected exists."
    filters: [is_onboarding_completed: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: count_success_plan_completed_on_time {
    group_label: "Onboarding Metrics"
    label: "Count SPs Completed On Time"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans completed on time."
    filters: [is_completed_on_time: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_completed_on_time {
    group_label: "Onboarding Metrics"
    label: "% SPs Completed On Time"
    type: number
    sql: ${count_success_plan_completed_on_time} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans completed on time."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_completed_on_time_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "Count SPs Completed On Time (exc. delays)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans completed on time, excluding OBM preventable delays."
    filters: [is_completed_on_time_excluding_delays: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_completed_on_time_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "% SPs Completed On Time (exc. delays)"
    type: number
    sql: ${count_success_plan_completed_on_time_excluding_delays} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans completed on time, excluding OBM preventable delays."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_commitment_delivery {
    group_label: "Onboarding Metrics"
    label: "Count SPs Commitment Delivery"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans counting towards the commitment delivery."
    filters: [is_commitment_delivery: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_commitment_delivery {
    group_label: "Onboarding Metrics"
    label: "% SPs Commitment Delivery"
    type: number
    sql: ${count_success_plan_commitment_delivery} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans counting towards the commitment delivery."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_commitment_delivery_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "Count SPs Commitment Delivery (exc. delays)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans counting towards the commitment delivery, excluding OBM preventable delays."
    filters: [is_commitment_delivery_excluding_delays: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_commitment_delivery_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "% SPs Commitment Delivery (exc. delays)"
    type: number
    sql: ${count_success_plan_commitment_delivery_excluding_delays} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans counting towards the commitment delivery, excluding OBM preventable delays."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_delayed_sales {
    group_label: "Onboarding Metrics"
    label: "Count SPs Delayed (Sales)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct delayed success plans (based on Sales Expected Go-Live Date)."
    filters: [is_onboarding_delayed_sales: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_delayed_sales {
    group_label: "Onboarding Metrics"
    label: "% SPs Delayed (Sales)"
    type: number
    sql: ${count_success_plan_delayed_sales} / nullif(${count_success_plan},0) ;;
    description: "Percentage of delayed success plans (based on Sales Expected Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_delayed_sales_excluding_client_delays {
    group_label: "Onboarding Metrics"
    label: "Count SPs Delayed (Sales) exc. Client Delays"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct delayed success plans (based on Sales Expected Go-Live Date), excluding those affected by client delays."
    filters: [is_onboarding_delayed_sales: "yes", gainsight_activity_timeline.is_client_readiness_delay: "No"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_delayed_sales_excluding_client_delays {
    group_label: "Onboarding Metrics"
    label: "% SPs Delayed (Sales) exc. Client Delays"
    type: number
    sql: ${count_success_plan_delayed_sales_excluding_client_delays} / nullif(${count_success_plan_excluding_client_delays},0) ;;
    description: "Percentage of delayed success plans (based on Sales Expected Go-Live Date), excluding those affected by client delays."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_delayed_current {
    group_label: "Onboarding Metrics"
    label: "Count SPs Delayed (Current)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct delayed success plans (based on Current Expected Go-Live Date)."
    filters: [is_onboarding_delayed_current: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_delayed_current {
    group_label: "Onboarding Metrics"
    label: "% SPs Delayed (Current)"
    type: number
    sql: ${count_success_plan_delayed_current} / nullif(${count_success_plan},0) ;;
    description: "Percentage of delayed success plans (based on Current Expected Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_delayed_target {
    group_label: "Onboarding Metrics"
    label: "Count SPs Delayed (Target)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct delayed success plans (based on Target Go-Live Date)."
    filters: [is_onboarding_delayed_target: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_delayed_target {
    group_label: "Onboarding Metrics"
    label: "% SPs Delayed (Target)"
    type: number
    sql: ${count_success_plan_delayed_target} / nullif(${count_success_plan},0) ;;
    description: "Percentage of delayed success plans (based on Target Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_in_progress_success_plan {
    group_label: "Onboarding Metrics"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct in progress success plans"
    filters: [success_plan_status: "In Progress"]
    drill_fields: [success_plan_detail_v3*]
  }

  measure: count_in_progress_success_plan_closing_in_2months {
    group_label: "Onboarding Metrics"
    type: count_distinct
    sql: case when ${success_plan_status} = 'In Progress' and ${current_expected_go_live_date} between date_trunc(month, current_date()) and (date_trunc(month, current_date()) +  INTERVAL '2 MONTH') then ${success_plan_id} end ;;
    description: "Count distinct in progress success plans with expected go-live in 2 months"
    drill_fields: [success_plan_detail_v3*]
  }

  ### Revenue ###
  measure: sum_sales_price_cpq {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.sales_price_cpq ;;
    description: "Sum of sales price"
    drill_fields: [detail*]
  }

  measure: sum_initial_mrr_sales {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.initial_mrr_sales ;;
    description: "Sum of the intitial MRR from sales perspective"
    drill_fields: [detail*]
    value_format_name: currency_value_format_2dec
  }

  measure: sum_initial_mrr_obm {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.initial_mrr_obm ;;
    description: "Sum of the intitial MRR from OBM perspective"
    drill_fields: [detail*]
    value_format_name: currency_value_format_2dec
    link: {
      label: "OBM Initial MRR by Product"
      url: "
      {% assign vis_config = '{\"type\":\"looker_column\",\"show_value_labels\":true}' %}
      {{ initial_mrr_obm_product_detail._link }}&vis_config={{ vis_config | encode_uri }}&sorts=sum_initial_mrr_obm+desc"
    }
  }

  measure: sum_realized_mrr {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.realized_mrr ;;
    description: "Sum of the realized MRR"
    drill_fields: [detail*]
    value_format_name: currency_value_format_2dec
  }

  ### Contract ###
  measure: sum_sales_expected_total_quantity {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Sum of the total expected sales quantity"
    drill_fields: [detail*]
  }

  measure: sum_sales_expected_first_pay_cycle_quantity {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "Sum of the first pay-cycle expected sales quantity"
    drill_fields: [detail*]
  }

  measure: sum_obm_expected_first_paycycle_quantity {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.employees_onboarded ;;
    description: "Sum of employees onboarded"
    drill_fields: [detail*]
    link: {
      label: "Total Contracts Onboarded by Product"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"show_value_labels\" : true}' %}
      {{ obm_expected_first_paycycle_quantity_product_detail._link }}&vis_config={{ vis_config | encode_uri }}&sorts=sum_obm_expected_first_paycycle_quantity+desc"
    }
  }

  measure: sum_activated_contracts {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.activated_contracts ;;
    description: "Number of activated contracts within the success plan scope - by product:
    * GP, PEO, USP: Between Actual Go-Live Month Corrected and Closed Month + 3 months.
    * Other: Between Sales Expected Go-Live Month and Closed Month + 3 months."
    drill_fields: [detail*]
  }

  measure: sum_activated_contracts_project_duration {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.activated_contracts_project_duration ;;
    description: "Number of activated contracts within the success plan scope - by product, during the duration of the project:
    * GP, PEO, USP: Between Actual Go-Live Date Corrected and Closed Date.
    * Other: Between Sales Expected Go-Live Date and Closed Date."
    drill_fields: [detail*]
  }

  measure: sum_activated_contracts_first_cycle {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.activated_contracts_first_cycle ;;
    description: "SNumber of activated contracts within the success plan scope - by product:
    * GP, PEO, USP: Within Actual Go-Live Month Corrected.
    * Other: Within Sales Expected Go-Live Month."
    drill_fields: [detail*]
  }

  measure: obm_expected_first_paycycle_quantity_product_detail {
    drill_fields: [product, sum_obm_expected_first_paycycle_quantity]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: initial_mrr_obm_product_detail {
    drill_fields: [product, sum_initial_mrr_obm]
    hidden:yes
    sql: 1=1 ;;
  }

#}

}
