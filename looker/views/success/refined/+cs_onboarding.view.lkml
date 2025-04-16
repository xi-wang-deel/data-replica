include: "../base/cs_onboarding.view.lkml"

view:  +cs_onboarding {

# #####################
# MEASURES
# #####################

#{

  measure: sum_sales_expected_total_quantity {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Sum of the total expected sales quantity"
    drill_fields: [detail*]
  }

  measure: sum_sales_price_cpq {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.sales_price_cpq ;;
    description: "Sum of sales price"
    drill_fields: [detail*]
  }

  measure: sum_obm_expected_first_paycycle_quantity {
    group_label: "SP Onboarding Measures"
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
    group_label: "SP Contract Measures"
    type: sum
    sql: ${TABLE}.activated_contracts ;;
    description: "Sum of activated contracts within the success plan scope"
    drill_fields: [detail*]
  }

  measure: avg_days_onboarding_completion {
    group_label: "SP Onboarding Measures"
    type: average
    sql: ${TABLE}.days_onboarding_completion ;;
    description: "AVG of the number of days between the actual start date and closed date of a success plan"
    drill_fields: [success_plan_detail*]
  }

  measure: sum_sales_expected_first_pay_cycle_quantity {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "Sum of the first pay-cycle expected sales quantity"
    drill_fields: [detail*]
  }

  measure: sum_initial_mrr_sales {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.initial_mrr_sales ;;
    description: "Sum of the intitial MRR from sales perspective"
    drill_fields: [detail*]
    value_format_name: currency_value_format_2dec
  }

  measure: sum_initial_mrr_obm {
    group_label: "SP Onboarding Measures"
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
    group_label: "SP Contract Measures"
    type: sum
    sql: ${TABLE}.realized_mrr ;;
    description: "Sum of the realized MRR"
    drill_fields: [detail*]
    value_format_name: currency_value_format_2dec
  }

  measure: count_success_plan {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans"
    value_format_name: decimal_0
    drill_fields: [success_plan_detail*]
  }

  measure: count_organizations {
    group_label: "SP Organization Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count distinct organizations"
    value_format_name: decimal_0
    drill_fields: [organization_detail*]
  }

  measure: count_extended_success_plan {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct extended success plans"
    filters: [is_onboarding_delayed: "yes"]
    drill_fields: [extended_success_plan_detail*]
  }

  measure: count_success_plan_completed_on_time {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans completed on time."
    filters: [is_completed_on_time: "yes"]
    drill_fields: [success_plan_detail_v2*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_completed_on_time {
    group_label: "SP Measures"
    sql: ${count_success_plan_completed_on_time} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans completed on time."
    drill_fields: [success_plan_detail_v2*]
    value_format_name: percent_0
  }

  measure: count_success_plan_completed_on_time_excluding_delays {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans completed on time."
    filters: [is_completed_on_time_excluding_delays: "yes"]
    drill_fields: [success_plan_detail_v2*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_completed_on_time_excluding_delays {
    group_label: "SP Measures"
    sql: ${count_success_plan_completed_on_time_excluding_delays} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans completed on time."
    drill_fields: [success_plan_detail_v2*]
    value_format_name: percent_0
  }

  measure: count_success_plan_commitment_delivery {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans counting towards the commitment delivery."
    filters: [is_commitment_delivery: "yes"]
    drill_fields: [success_plan_detail_v2*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_commitment_delivery {
    group_label: "SP Measures"
    sql: ${count_success_plan_commitment_delivery} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans counting towards the commitment delivery."
    drill_fields: [success_plan_detail_v2*]
    value_format_name: percent_0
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

  measure: count_in_progress_success_plan {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct in progress success plans"
    filters: [success_plan_status: "In Progress"]
    drill_fields: [success_plan_detail*]
  }

  measure: count_inprogress_success_plan_closing_in_2months {
    group_label: "SP Measures"
    type: count_distinct
    sql: case when ${success_plan_status} = 'In Progress' and ${current_expected_go_live_date} between date_trunc(month, current_date()) and (date_trunc(month, current_date()) +  INTERVAL '2 MONTH') then ${success_plan_id} end ;;
    description: "Count distinct in progress success plans with expected go-live in 2 months"
    drill_fields: [success_plan_detail*]
  }

# ---------------- Drill Sets ----------------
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
      avg_days_onboarding_completion,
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
        actual_go_live_corrected_date,
        is_completed_on_time,
        is_completed_on_time_excluding_delays,
        is_commitment_delivery,
        avg_days_onboarding_completion,
        sum_initial_mrr_obm,
        sum_obm_expected_first_paycycle_quantity
      ]
    }

    set: extended_success_plan_detail {
      fields: [
        success_plan_id,
        success_plan_name,
        obm,
        success_plan_type,
        expected_first_payroll_start_date,
        current_expected_go_live_date,
        organization_id,
        dim_organization.company_name,
        avg_days_onboarding_completion,
        sum_initial_mrr_obm,
        sum_obm_expected_first_paycycle_quantity
      ]
    }

#}

}
