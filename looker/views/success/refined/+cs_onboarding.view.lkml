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
      owner_name,
      count_success_plan,
      sum_obm_expected_first_pay_cycle_mrr
    ]
  }

  set: success_plan_detail {
    fields: [
      success_plan_id,
      success_plan_name,
      owner_name,
      success_plan_type,
      organization_id,
      dim_organization.company_name,
      dim_organization.account_name,
      is_high_potential_account,
      closed_month,
      avg_days_onboarding_closure,
      sum_obm_expected_first_pay_cycle_mrr,
      sum_obm_expected_first_pay_cycle_quantity
    ]
  }

  set: success_plan_detail_v2 {
    fields: [
      organization_id,
      dim_organization.company_name,
      success_plan_id,
      success_plan_name,
      owner_name,
      success_plan_type,
      of_expected_go_live_date,
      current_expected_go_live_date,
      latest_commitment_month,
      actual_go_live_date,
      is_completed_on_time,
      is_completed_on_time_excluding_delays,
      is_commitment_delivery,
      avg_days_onboarding_closure,
      sum_obm_expected_first_pay_cycle_mrr,
      sum_obm_expected_first_pay_cycle_quantity
    ]
  }

  set: success_plan_detail_v3 {
    fields: [
      salesforce_opportunities.order_form_signed_date,
      cs_onboarding.created_at_time,
      cs_onboarding.onboarding_assignment_time,
      cs_onboarding.organization_id,
      cs_onboarding.success_plan_id,
      dim_organization.company_name,
      dim_organization.account_owner,
      cs_onboarding.obm,
      cs_onboarding.success_plan_name,
      cs_onboarding.success_plan_type,
      cs_onboarding.product,
      cs_onboarding.days_obm_assigned_to_first_status_movement,
      cs_onboarding.of_expected_go_live_date,
      cs_onboarding.current_expected_go_live_date,
      cs_onboarding.target_go_live_date,
      cs_onboarding.target_gld_delta,
      cs_onboarding.actual_go_live_date,
      cs_onboarding.days_onboarding_delay,
      cs_onboarding.days_onboarding_delay_forecast,
      cs_onboarding.is_client_delay,
      cs_onboarding.current_onboarding_timeline_update_type,
      cs_onboarding.current_onboarding_delay_reason,
      cs_onboarding.current_notes_plain_text
    ]
  }

#}

##################
#----DIMENSIONS----#
##################

#{

  dimension: org_size_flag {
    group_label: "Onboarding Metrics"
    type: string
    sql: case when ${TABLE}.sales_expected_total_quantity > 300 then 'Over 300 Workers'
              when ${TABLE}.sales_expected_total_quantity > 100 then 'Over 100 Workers'
              else '100 or Fewer Workers'
          end ;;
    description: "Shows the sales expected total quantity of workers that an org will have"
    drill_fields: [success_plan_detail_v3*]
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
    filters: [is_client_delay: "no"]
    description: "Count distinct success plans where no Client related timeline update activity (aka Delay) is logged."
    value_format_name: decimal_0
    drill_fields: [success_plan_detail_v3*]
  }

  ### Onboarding ###
  measure: avg_hours_system_sync {
    group_label: "Onboarding Metrics"
    label: "AVG Hours System Sync"
    type: average
    sql: ${TABLE}.hours_system_sync ;;
    description: "Average number of hours between Onboarding Project Onboarding Assignment Timestamp and Success Plan Created At."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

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

  measure: avg_target_gld_delta {
    group_label: "Onboarding Metrics"
    label: "AVG Target GLD Delta"
    type: average
    sql: ${TABLE}.target_gld_delta ;;
    description: "Average number of days between Sales Expected Go-Live Date and Target Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_target_gld_delta_only_with_target_gld_delta {
    group_label: "Onboarding Metrics"
    label: "AVG Target GLD Delta (only SPs with Target GLD Delta)"
    type: average
    sql: ${TABLE}.target_gld_delta ;;
    filters: [has_target_gld_delta: "Yes"]
    description: "Average number of days between Sales Expected Go-Live Date and Target Go-Live Date. Taking into account only SPs where Target Go-Live Date is greater than Sales Expected Go-Live Date."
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

  measure: avg_days_onboarding_go_live {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Go-Live"
    type: average
    sql: ${TABLE}.days_onboarding_go_live ;;
    description: "Average number of days between Active Date and Actual Go-Live Date Corrected for a CS Success Plan Onboarding."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay"
    type: average
    sql: ${TABLE}.days_onboarding_delay ;;
    description: "Average number of days between Delay Cutoff Date (based on Target Go-Live Date) and Actual Go-Live Date, for delayed success plans only."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: avg_days_onboarding_delay_full {
    group_label: "Onboarding Metrics"
    label: "AVG Days Onboarding Delay Full"
    type: average
    sql: ${TABLE}.days_onboarding_delay_full ;;
    description: "Average number of days between Target Go-Live Date and Actual Go-Live Date, for delayed success plans only."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_2
  }

  measure: count_success_plan_with_target_gld_delta {
    group_label: "Onboarding Metrics"
    label: "Count SPs w/ Target GLD Delta"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct success plans where Target Go-Live Date is greater than Sales Expected Go-Live Date."
    filters: [has_target_gld_delta: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_with_target_gld_delta {
    group_label: "Onboarding Metrics"
    label: "% SPs w/ Target GLD Delta"
    type: number
    sql: ${count_success_plan_with_target_gld_delta} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans where Target Go-Live Date is greater than Sales Expected Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_completed {
    group_label: "Onboarding Metrics"
    label: "Count SPs Completed"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct success plans where an Actual Go-Live Date exists."
    filters: [is_onboarding_completed: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: count_success_plan_completed_on_time {
    group_label: "Onboarding Metrics"
    label: "Count SPs Completed On Time"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans completed on time.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date."
    filters: [is_completed_on_time: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_completed_on_time {
    group_label: "Onboarding Metrics"
    label: "% SPs Completed On Time"
    type: number
    sql: ${count_success_plan_completed_on_time} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans completed on time.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_completed_on_time_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "Count SPs Completed On Time (exc. delays)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans completed on time, excluding OBM preventable delays.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date."
    filters: [is_completed_on_time_excluding_delays: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_completed_on_time_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "% SPs Completed On Time (exc. delays)"
    type: number
    sql: ${count_success_plan_completed_on_time_excluding_delays} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans completed on time, excluding OBM preventable delays.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_commitment_delivery {
    group_label: "Onboarding Metrics"
    label: "Count SPs Commitment Delivery"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans counting towards the commitment delivery.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date."
    filters: [is_commitment_delivery: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_commitment_delivery {
    group_label: "Onboarding Metrics"
    label: "% SPs Commitment Delivery"
    type: number
    sql: ${count_success_plan_commitment_delivery} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans counting towards the commitment delivery.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_commitment_delivery_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "Count SPs Commitment Delivery (exc. delays)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans counting towards the commitment delivery, excluding OBM preventable delays.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date."
    filters: [is_commitment_delivery_excluding_delays: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_commitment_delivery_excluding_delays {
    group_label: "Onboarding Metrics"
    label: "% SPs Commitment Delivery (exc. delays)"
    type: number
    sql: ${count_success_plan_commitment_delivery_excluding_delays} / nullif(${count_success_plan},0) ;;
    description: "Percentage of success plans counting towards the commitment delivery, excluding OBM preventable delays.
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_delayed {
    group_label: "Onboarding Metrics"
    label: "Count SPs Delayed"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct delayed success plans (based on Target Go-Live Date)."
    filters: [is_onboarding_delayed: "yes"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_delayed {
    group_label: "Onboarding Metrics"
    label: "% SPs Delayed"
    type: number
    sql: ${count_success_plan_delayed} / nullif(${count_success_plan},0) ;;
    description: "Percentage of delayed success plans (based on Target Go-Live Date)."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: count_success_plan_delayed_excluding_client_delays {
    group_label: "Onboarding Metrics"
    label: "Count SPs Delayed (exc. Client Delays)"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count of distinct delayed success plans (based on Target Go-Live Date), excluding client delays."
    filters: [is_onboarding_delayed: "yes", is_client_delay: "no"]
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_success_plan_delayed_excluding_client_delays {
    group_label: "Onboarding Metrics"
    label: "% SPs Delayed (exc. Client Delays)"
    type: number
    sql: ${count_success_plan_delayed_excluding_client_delays} / nullif(${count_success_plan_excluding_client_delays},0) ;;
    description: "Percentage of delayed success plans (based on Target Go-Live Date), excluding client delays."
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
    value_format_name: decimal_0
  }

  measure: count_in_progress_success_plan_closing_in_2months {
    group_label: "Onboarding Metrics"
    type: count_distinct
    sql: case when ${success_plan_status} = 'In Progress' and ${current_expected_go_live_date} between date_trunc(month, current_date()) and (date_trunc(month, current_date()) +  INTERVAL '2 MONTH') then ${success_plan_id} end ;;
    description: "Count distinct in progress success plans with expected go-live in 2 months"
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  ### Revenue ###
  measure: avg_price {
    group_label: "Revenue Metrics"
    type: average
    sql: ${TABLE}.price ;;
    description: "Average price per employee."
    drill_fields: [detail*]
    value_format_name: usd_0
  }

  measure: sum_initial_mrr_sales {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.initial_mrr_sales ;;
    description: "Sum of the initial MRR from sales perspective"
    drill_fields: [detail*]
    value_format_name: usd_0
  }

  measure: sum_obm_expected_first_pay_cycle_mrr {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_mrr ;;
    description: "Sum of the first cycle's expected MRR from the OBM's perspective"
    drill_fields: [detail*]
    value_format_name: usd_0
    link: {
      label: "OBM Initial MRR by Product"
      url: "
      {% assign vis_config = '{\"type\":\"looker_column\",\"show_value_labels\":true}' %}
      {{ obm_expected_first_pay_cycle_mrr_product_detail._link }}&vis_config={{ vis_config | encode_uri }}&sorts=sum_obm_expected_first_pay_cycle_mrr+desc"
    }
  }

  measure: sum_realized_mrr {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.realized_mrr ;;
    description: "Sum of the realized MRR. It is determined by multiplying the activated contracts by the sales price."
    drill_fields: [detail*]
    value_format_name: usd_0
  }

  measure: sum_realized_mrr_project_duration {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.realized_mrr_project_duration ;;
    description: "Sum of the realized MRR (project duration). It is determined by multiplying the activated contracts (project duration) by the sales price."
    drill_fields: [detail*]
    value_format_name: usd_0
  }

  measure: perc_revenue_realization_first_cycle {
    group_label: "Revenue Metrics"
    label: "% Revenue Realization (First Cycle)"
    type: number
    sql: ${sum_realized_mrr_project_duration} / nullif(${sum_obm_expected_first_pay_cycle_mrr}, 0);;
    description: "% Revenue Realization (First Cycle), calculated by dividing Realized MRR (Project Duration) by OBM Expected First Pay Cycle MRR."
    value_format_name: percent_0
  }

  measure: sum_realized_mrr_first_cycle {
    group_label: "Revenue Metrics"
    type: sum
    sql: ${TABLE}.realized_mrr_first_cycle ;;
    description: "Sum of the realized MRR (first cycle). It is determined by multiplying the activated contracts (first cycle) by the sales price."
    drill_fields: [detail*]
    value_format_name: usd_0
  }

  ### Contract ###
  measure: sum_sales_expected_total_quantity {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Sum of the total expected sales quantity"
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: sum_sales_expected_first_pay_cycle_quantity {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "First pay-cycle expected based on Order Form commitment. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: sum_obm_expected_first_pay_cycle_quantity {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity ;;
    description: "First pay-cycle expected based on the OBM's input. Unpivoted from product specific total expected sales quantities."
    drill_fields: [success_plan_detail_v3*]
    link: {
      label: "Total Contracts Onboarded by Product"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"show_value_labels\" : true}' %}
      {{ obm_expected_first_pay_cycle_quantity_product_detail._link }}&vis_config={{ vis_config | encode_uri }}&sorts=sum_obm_expected_first_pay_cycle_quantity+desc"
    }
    value_format_name: decimal_0
  }

  measure: sum_activated_contracts {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.activated_contracts ;;
    description: "Number of attributed contracts contracts with first generated invoice within the success plan scope (by product). In case there are no generated invoices, default to First Revenue Date / Activation Date / Creation Date - in this order:
    * GP, PEO, USP: Between Actual Go-Live Month (or Current Expected Go-Live Month) and Closed Month + 3 months.
    * Other: Between Current Expected Go-Live Month / OF Go-Live Month and Closed Month + 3 months."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: sum_activated_contracts_project_duration {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.activated_contracts_project_duration ;;
    description: "Number of attributed contracts contracts with first generated invoice within the duration of the success plan (by product). In case there are no generated invoices, default to First Revenue Date / Activation Date / Creation Date - in this order:
    * GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on the same month or before the month of Actual Go-Live Date or Closed Date - whichever is greater.
    * Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is between the first day of the month of Actual Go-Live Date or Closed Date - whichever is lesser - and the last day of the month of Actual Go-Live Date or Closed Date - whichever is greater."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: perc_contract_realization_first_cycle {
    group_label: "Contract Metrics"
    label: "% Contract Realization (First Cycle)"
    type: number
    sql: ${sum_activated_contracts_project_duration} / nullif(${sum_obm_expected_first_pay_cycle_quantity}, 0);;
    description: "Percentage of expected first cycle contracts realized."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: percent_0
  }

  measure: sum_activated_contracts_first_cycle {
    group_label: "Contract Metrics"
    type: sum
    sql: ${TABLE}.activated_contracts_first_cycle ;;
    description: "Number of attributed contracts contracts with first generated invoice within the first cycle of the success plan (by product). In case there are no generated invoices, default to First Revenue Date / Activation Date / Creation Date - in this order:
    * GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on or before the month of Actual Go-Live Date.
    * Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is within the month of Actual Go-Live Date."
    drill_fields: [success_plan_detail_v3*]
    value_format_name: decimal_0
  }

  measure: obm_expected_first_pay_cycle_quantity_product_detail {
    drill_fields: [primary_product_code, sum_obm_expected_first_pay_cycle_quantity]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: obm_expected_first_pay_cycle_mrr_product_detail {
    drill_fields: [primary_product_code, sum_obm_expected_first_pay_cycle_mrr]
    hidden:yes
    sql: 1=1 ;;
  }

#}

}
