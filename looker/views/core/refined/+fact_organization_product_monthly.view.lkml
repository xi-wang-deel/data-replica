include: "../base/fact_organization_product_monthly.view.lkml"

view: +fact_organization_product_monthly {

##################
#----CUSTOM DIMENSIONS----#
##################

  parameter: dimension_selection {
    group_label: "Self Service"
    description: "Lets a user pick a segmentation to break down charts/tables by, e.g. Business Unit"
    type: string
    allowed_value: {value: "Organization ID"}
    allowed_value: {value: "Region"}
    allowed_value: {value: "Sub-Region"}
    allowed_value: {value: "Segment"}
    allowed_value: {value: "Business Unit"}
    allowed_value: {value: "Primary Product"}
    allowed_value: {value: "All Dimensions"}
  }

    dimension: selected_dimension {
    group_label: "Self Service"
    description: "Dynamic grouping based on the Segmentation value"
    type: string
    sql:
      case
        when {% parameter dimension_selection %} = 'Organization ID' then  ${organization_id}
        when {% parameter dimension_selection %} = 'Region' then  ${region}
        when {% parameter dimension_selection %} = 'Sub-Region' then ${sub_region}
        when {% parameter dimension_selection %} = 'Segment' then ${segment}
        when {% parameter dimension_selection %} = 'Business Unit' then  ${business_unit}
        when {% parameter dimension_selection %} = 'Primary Product' then ${primary_product_code}
        else null
      end ;;
  }

  dimension: has_product {
    hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered or business_unit._is_selected or business_unit._is_filtered
       or (selected_dimension._is_selected and (dimension_selection._parameter_value == "'Primary Product'" or dimension_selection._parameter_value == "'Business Unit'"))
           %}
          true
        {% else %}
          false
        {% endif %} ;;
  }

  dimension: default_value {
    hidden: yes
    type: string
    sql: {% if organization_id._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Organization ID'") %}
      'no_region_attributed'
    {% elsif region._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Region'") %}
      'no_region_attributed'
    {% elsif sub_region._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Sub-Region'") %}
      'no_sub_region_attributed'
    {% elsif segment._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Segment'") %}
      'no_segment_attributed'
    {% elsif business_unit._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Business Unit'") %}
      'no_business_unit_attributed'
    {% elsif primary_product_code._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Primary Product'") %}
      'no_primary_product_attributed'
    {% else %}
      'no_dimension_selected'
    {% endif %} ;;
    description: "This field stores the default values for each of our main dims, can be used for excluding default values as a dashboard filter"
  }

  dimension: exclude_unattributed {
    group_label: "Booleans"
    type: yesno
    sql: ${organization_id} != ${default_value}
          and ${region} != ${default_value}
          and ${sub_region} != ${default_value}
          and ${segment} != ${default_value}
          and ${business_unit} != ${default_value}
          and ${primary_product_code} != ${default_value} ;;
    description: "Set to Yes to exclude default values, e.g. 'no_region_attributed'"
  }

  dimension: is_current_quarter {
    hidden: yes
    type: yesno
    sql: date_trunc(quarter, ${TABLE}.reporting_month) = date_trunc(quarter, current_date()) ;;
  }

  dimension: is_latest_complete_month_in_quarter {
    hidden: yes
    type: yesno
    sql: case
          when date_trunc(quarter, ${TABLE}.reporting_month) < date_trunc(quarter, current_date()) then month(${TABLE}.reporting_month) in (3,6,9,12)
          -- month 1 in current quarter, then aggregate month 1
          when ${is_current_quarter} and month(current_date()) in (1,4,7,10) then month(${TABLE}.reporting_month) in (1,4,7,10)
          -- month 2 or 3 in current quarter, then aggregate previous month
          when ${is_current_quarter} then month(${TABLE}.reporting_month) = month(current_date()) - 1
          else false
      end ;;
    description: "Boolean field to select the reporting_months used for aggregating quarterly metrics by choosing the latest complete reporting_month in the quarter.
      For past quarters, it is always Mar/Jun/Sep/Dec.
      If we are in month 1 in the current quarter, aggregate month 1.
      If we are in month 2 or 3 in the current quarter, aggregate the previous month (i.e. the latest complete month).
      All other months are false/not used."
  }

  dimension: is_current_year {
    hidden: yes
    type: yesno
    sql: year(${TABLE}.reporting_month) = year(current_date()) ;;
  }

  dimension: is_latest_complete_month_in_year {
    hidden: yes
    type: yesno
    sql: case
        when year(${TABLE}.reporting_month) < year(current_date()) then month(${TABLE}.reporting_month) = 12
        -- month 1 in current year, then aggregate month 1
        when ${is_current_year} and month(current_date()) = 1 then month(${TABLE}.reporting_month) = 1
        -- all other months in current year, then aggregate previous month
        when ${is_current_year} then month(${TABLE}.reporting_month) = month(current_date()) - 1
        else false
    end ;;
    description: "Boolean field to select the reporting_months used for aggregating yearly metrics by choosing the latest complete reporting_month in the year.
    For past years, it is always Dec.
    If we are in month 1 in the current year, aggregate month 1.
    For all other months in the current year, aggregate the latest complete month.
    All other months are false/not used."
  }

##################
#----CORE MEASURES----#
##################

#{

  measure: count_contracts_active_monthly {
    group_label: "Contracts"
    label: "# Contracts Active Monthly"
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
    type: number
    sql: ${contracts_active_monthly} ;;
    drill_fields: [detail*, count_contracts_active_monthly]
  }

  measure: count_contracts_active_eom {
    group_label: "Contracts"
    label: "# Contracts Active EOM"
    description: "Distinct count of contracts active for an organization at the end of a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
    type: number
    sql: ${contracts_active_eom} ;;
    drill_fields: [detail*, count_contracts_active_eom]
  }

  measure: count_contracts_new {
    group_label: "Contracts"
    label: "# Contracts New"
    description: "Distinct count of new contracts (activated) for an organization in a given time period."
    type: number
    sql: ${contracts_new} ;;
    drill_fields: [detail*, count_contracts_new]
  }

  measure: count_contracts_ended {
    group_label: "Contracts"
    label: "# Contracts Ended"
    description: "Count of contracts that ended (is_contract_ended = true) for an organization in given time period."
    type: number
    sql: ${contracts_ended} ;;
    drill_fields: [detail*, count_contracts_ended]
  }

  measure: count_terminations_executed {
    group_label: "Contracts"
    label: "# Terminations"
    description: "Count of terminations executed by an organization in given time period. This is captured across all contacts types."
    type: number
    sql: ${terminations_executed} ;;
    drill_fields: [detail*, count_terminations_executed]
  }

  measure: count_terminations_addressable_executed {
    group_label: "Contracts"
    label: "# Terminations Addressable"
    description: "Count of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
    type: number
    sql: ${terminations_addressable_executed} ;;
    drill_fields: [detail*, count_terminations_addressable_executed]
  }

  measure: count_engage_plugins_active_monthly {
    group_label: "Product Usage"
    label: "# Engage Plugins Active Monthly"
    description: "Distinct count of engage plugins with a status = active in a given month"
    type: number
    sql: ${engage_plugins_active_monthly} ;;
    drill_fields: [detail*, count_engage_plugins_active_monthly]
  }

  ## Zendesk

  measure: count_zd_tickets_created {
    group_label: "Zendesk Tickets"
    label: "# ZD Tickets Created"
    description: "Count of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
    type: number
    sql: ${zd_tickets_created} ;;
    drill_fields: [detail*, count_zd_tickets_created]
  }

  measure: count_zd_tickets_reopened_by_end_user {
    group_label: "Zendesk Tickets"
    label: "# ZD Tickets Reopened by End-user"
    description: "Count of Zendesk tickets reopened from solved by an end user for an organization in a given time range."
    type: number
    sql: ${zd_tickets_reopened_by_end_user} ;;
    drill_fields: [detail*, count_zd_tickets_reopened_by_end_user]
  }


  measure: count_zd_tickets_first_escalated {
    group_label: "Zendesk Tickets"
    label: "# ZD Tickets Escalated"
    description: "Count of Zendesk tickets escalated to the first assigned escalation agent in a given time range"
    type: number
    sql: ${zd_tickets_first_escalated} ;;
    drill_fields: [detail*, count_zd_tickets_first_escalated]
  }

  measure: count_zd_tickets_solved {
    group_label: "Zendesk Tickets"
    label: "# ZD Tickets Solved"
    description: "Count of Zendesk tickets solved in a given time frame. This only includes the times they were solved for the final time (ie. not reopened)."
    type: number
    sql: ${zd_tickets_solved} ;;
    drill_fields: [detail*, count_zd_tickets_solved]
  }

  measure: count_zd_tickets_first_solved {
    hidden: yes
    group_label: "Zendesk Tickets"
    label: "# ZD Tickets First Solved"
    description: "Count of Zendesk tickets first solved in a given time frame. This only includes tickets that may have since been reopened."
    type: number
    sql: ${zd_tickets_first_solved} ;;
    drill_fields: [detail*, count_zd_tickets_first_solved]
  }

  measure: pct_zd_tickets_first_escalated {
    group_label: "Zendesk Tickets"
    label: "% ZD Tickets Escalated"
    description: "The percent of Zendesk tickets escalated to the first assigned escalation agent in a given time range. The denominator for this metric is total ticket count."
    type: number
    value_format_name: percent_0
    sql: ${count_zd_tickets_first_escalated} / nullif(${count_zd_tickets_created}, 0) ;;
    drill_fields: [detail*, count_zd_tickets_first_escalated]
  }

  measure: pct_zd_tickets_reopened {
    group_label: "Zendesk Tickets"
    label: "% ZD Tickets Reopened"
    description: "The percent of Zendesk tickets escalated to the first assigned escalation agent in a given time range. The denominator for this metric is tickets that were first solved in this month."
    type: number
    value_format_name: percent_0
    sql: ${count_zd_tickets_reopened_by_end_user} / nullif(${count_zd_tickets_first_solved}, 0) ;;
    drill_fields: [detail*, count_zd_tickets_reopened_by_end_user, count_zd_tickets_first_solved]
  }

  measure: sum_zd_csat_total_score {
    hidden: yes
    group_label: "Zendesk Tickets"
    description: "Sum of all CSAT scores of all tickets for this organization/product in a given time frame."
    type: number
    sql: ${zd_csat_total_score} ;;
    drill_fields: [detail*, count_zd_tickets_solved]
  }

  measure: count_zd_csats {
    group_label: "Zendesk Tickets"
    label: "# ZD CSAT Reviews"
    description: "Count of ZD CSAT reviews submitted in a given time frame."
    type: number
    sql: ${zd_csats} ;;
    drill_fields: [detail*, count_zd_csats]
  }

  measure: count_zd_positive_csats {
    group_label: "Zendesk Tickets"
    label: "# ZD Positive CSAT Reviews"
    description: "Count of positive (score of 4 or 5) ZD CSAT reviews submitted in a given time frame."
    type: number
    sql: ${zd_positive_csats} ;;
    drill_fields: [detail*, count_zd_positive_csats]
  }

  measure: count_zd_neutral_csats {
    group_label: "Zendesk Tickets"
    label: "# ZD Neutral CSAT Reviews"
    description: "Count of neutral (score of 3) ZD CSAT reviews submitted in a given time frame."
    type: number
    sql: ${zd_neutral_csats} ;;
    drill_fields: [detail*, count_zd_neutral_csats]
  }

  measure: count_zd_negative_csats {
    group_label: "Zendesk Tickets"
    label: "# ZD Negative CSAT Reviews"
    description: "Count of negative (score of 1 or 2) ZD CSAT reviews submitted in a given time frame."
    type: number
    sql: ${zd_negative_csats} ;;
    drill_fields: [detail*, count_zd_negative_csats]
  }

  measure: pct_zd_positive_csats {
    group_label: "Zendesk Tickets"
    label: "% ZD Positive CSAT Reviews"
    description: "Percentage of ZD CSAT reviews submitted that were positive."
    type: number
    value_format_name: percent_2
    sql: ${count_zd_positive_csats}/nullif(${count_zd_csats}, 0);;
    drill_fields: [detail*, count_zd_negative_csats]
  }

  measure: avg_csat_score {
    group_label: "Zendesk Tickets"
    label: "Avg ZD CSAT Score"
    description: "Average of ZD CSAT scores submitted in a given time frame."
    type: number
    value_format_name: decimal_2
    sql: ${sum_zd_csat_total_score}/nullif(${count_zd_csats},0) ;;
    drill_fields: [detail*, sum_zd_csat_total_score, count_zd_csats, avg_csat_score]
  }

  measure: count_zd_frt_breaches {
    group_label: "Zendesk Tickets"
    label: "# ZD FRT Breaches"
    description: "Count of FRT breaches on Zendesk tickets"
    type: number
    sql: ${zd_frt_breaches} ;;
    drill_fields: [detail*, count_zd_frt_breaches]
  }

  measure: count_zd_nrt_breaches {
    group_label: "Zendesk Tickets"
    label: "# ZD NRT Breaches"
    description: "Count of NRT breaches on Zendesk tickets"
    type: number
    sql: ${zd_nrt_breaches} ;;
    drill_fields: [detail*, count_zd_nrt_breaches]
  }

  measure: count_zd_frt_instances {
    hidden: yes
    group_label: "Zendesk Tickets"
    label: "# ZD FRT Instances"
    description: "Count of FRT instances on Zendesk tickets"
    type: number
    sql: ${zd_frt_instances} ;;
    drill_fields: [detail*, count_zd_frt_instances]
  }

  measure: count_zd_nrt_instances {
    hidden: yes
    group_label: "Zendesk Tickets"
    label: "# ZD NRT Instances"
    description: "Count of NRT instances on Zendesk tickets"
    type: number
    sql: ${zd_nrt_instances} ;;
    drill_fields: [detail*, count_zd_nrt_instances]
  }

  measure: sum_zd_total_business_hours_used_to_fulfill_frt {
    hidden: yes
    group_label: "Zendesk Tickets"
    label: "# ZD FRT Business Hours"
    description: "Total number of business hours used to fulfill FRT on ZD tickets"
    type: number
    sql: ${zd_total_business_seconds_used_to_fulfill_frt}/3600 ;;
    drill_fields: [detail*, sum_zd_total_business_hours_used_to_fulfill_frt]
  }

  measure: sum_zd_total_business_hours_used_to_fulfill_nrt {
    hidden: yes
    group_label: "Zendesk Tickets"
    label: "# ZD NRT Business Hours"
    description: "Total number of business hours used to fulfill NRT on ZD tickets"
    type: number
    sql: ${zd_total_business_seconds_used_to_fulfill_nrt}/3600 ;;
    drill_fields: [detail*, sum_zd_total_business_hours_used_to_fulfill_nrt]
  }

  measure: avg_zd_frt_business_hours {
    group_label: "Zendesk Tickets"
    label: "Avg ZD FRT Business Hours"
    description: "Average hours to fulfill ZD FRT excluding weekends"
    type: number
    value_format_name: decimal_2
    sql: ${sum_zd_total_business_hours_used_to_fulfill_frt}/nullif(${count_zd_frt_instances}, 0) ;;
    drill_fields: [detail*, sum_zd_total_business_hours_used_to_fulfill_frt, count_zd_frt_instances]
  }

  measure: avg_zd_nrt_business_hours {
    group_label: "Zendesk Tickets"
    label: "Avg ZD NRT Business Hours"
    description: "Average hours to fulfill ZD NRT excluding weekends"
    type: number
    value_format_name: decimal_2
    sql: ${sum_zd_total_business_hours_used_to_fulfill_nrt}/nullif(${count_zd_nrt_instances}, 0) ;;
    drill_fields: [detail*, sum_zd_total_business_hours_used_to_fulfill_nrt, count_zd_frt_instances]
  }

  measure: pct_frt_breaches {
    group_label: "Zendesk Tickets"
    label: "% FRT Breaches"
    description: "Percentage of FRT instances that breached"
    type: number
    value_format_name: percent_2
    sql: ${count_zd_frt_breaches}/nullif(${count_zd_frt_instances}, 0) ;;
    drill_fields: [detail*, count_zd_frt_breaches, count_zd_frt_instances]
  }

  measure: pct_nrt_breaches {
    group_label: "Zendesk Tickets"
    label: "% NRT Breaches"
    description: "Percentage of NRT instances that breached"
    type: number
    value_format_name: percent_2
    sql: ${count_zd_nrt_breaches}/nullif(${count_zd_nrt_instances}, 0) ;;
    drill_fields: [detail*, count_zd_nrt_instances, count_zd_nrt_instances]
  }

  measure: sum_total_ops_support_cases_created {
    group_label: "Support Cases"
    label: "# Support Cases"
    description: "Total number of Support Cases created"
    type: number
    sql: ${total_ops_support_cases_created} ;;
    drill_fields: [detail*, sum_total_ops_support_cases_created]
  }

  measure: sum_total_ops_support_cases_created_payroll {
    group_label: "Support Cases"
    label: "# Support Cases - Payroll"
    description: "Total number of Payroll Support Cases created.  Only includes cases that were ultimately resolved by the Payroll team."
    type: number
    sql: ${total_ops_support_cases_created_payroll} ;;
    drill_fields: [detail*, total_ops_support_cases_created_payroll]
  }

  measure: pct_contact_rate_support_cases {
    label: "Contact Rate - Support Cases"
    group_label: "Support Cases"
    description: "Rate of Support Cases per active contracts at the end of the month. Calculated as total_ops_support_cases_created divided by count_contracts_active_eom."
    type: number
    value_format_name: percent_2
    sql: ifnull(${sum_total_ops_support_cases_created}, 0) / nullif(${count_contracts_active_eom}, 0) ;;
    drill_fields: [detail*, total_ops_support_cases_created, count_contracts_active_eom, pct_contact_rate_support_cases]
  }

  measure: contact_rate_payroll_support_cases {
    label: "Contact Rate - Payroll Support Cases"
    group_label: "Support Cases"
    description: "Rate of Payroll-related Support Cases (resolved by Payroll team) per active contract at the end of the month. Calculated as total_ops_support_cases_created_payroll divided by count_contracts_active_eom."
    type: number
    value_format_name: percent_2
    sql: ifnull(${sum_total_ops_support_cases_created_payroll}, 0) / nullif(${count_contracts_active_eom}, 0) ;;
    drill_fields: [detail*, total_ops_support_cases_created_payroll, count_contracts_active_eom, contact_rate_payroll_support_cases]
  }

  measure: count_csat_reviews_submitted {
    group_label: "Product CSAT"
    label: "# Reviews"
    description: "Count of total CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
    type: number
    sql: ${csat_reviews_submitted} ;;
    drill_fields: [detail*, count_csat_reviews_submitted]
  }

  measure: count_csat_reviews_submitted_good {
    group_label: "Product CSAT"
    label: "# Reviews Good"
    description: "Count of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: number
    sql: ${csat_reviews_submitted_good} ;;
    drill_fields: [detail*, count_csat_reviews_submitted_good]
  }

  measure: count_csat_reviews_submitted_bad {
    group_label: "Product CSAT"
    label: "# Reviews Bad"
    description: "Count of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: number
    sql: ${csat_reviews_submitted_bad} ;;
    drill_fields: [detail*, count_csat_reviews_submitted_bad]
  }

  measure: count_csat_reviews_submitted_neutral {
    group_label: "Product CSAT"
    label: "# Reviews Neutral"
    description: "Count of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: number
    sql: ${csat_reviews_submitted_neutral} ;;
    drill_fields: [detail*, count_csat_reviews_submitted_neutral]
  }

  measure: pct_csat_reviews_good {
    group_label: "Product CSAT"
    label: "% CSAT Reviews Good"
    description: "The percent of CSAT reviews that were good in a given time range. The denominator for this metric is total CSAT review count."
    type: number
    value_format_name: percent_0
    sql: ${count_csat_reviews_submitted_good} / nullif(${count_csat_reviews_submitted}, 0) ;;
    drill_fields: [detail*, count_csat_reviews_submitted_good, count_csat_reviews_submitted_bad, count_csat_reviews_submitted]
  }

  measure: count_contracts_payable {
    group_label: "Contracts"
    label: "# Contracts Payable"
    description: "Distinct count of contracts with paid/issued invoices in a given month paid by the organization"
    type: number
    sql: ${contracts_payable} ;;
    drill_fields: [detail*, count_contracts_payable]
  }

  measure: count_contracts_payable_new {
    group_label: "Contracts"
    label: "# New Contracts Payable"
    description: "Distinct count of contracts with paid/issued invoices for the first time EVER, in a given month paid by the organization"
    type: number
    sql: ${contracts_payable_new} ;;
    drill_fields: [detail*, count_contracts_payable_new]
  }


  measure: count_contracts_payable_activated {
    group_label: "Contracts"
    label: "# Activated Contracts Payable"
    description: "Distinct count of contracts that became payable in a given month, but weren't payable in the previous month"
    type: number
    sql: ${contracts_payable_activated} ;;
    drill_fields: [detail*, count_contracts_payable_activated]
  }

  measure: count_contracts_payable_deactivated {
    group_label: "Contracts"
    label: "# Deactivated Contracts Payable"
    description: "Total number of contracts that aren't payable in a given month, but were payable in the previous month"
    type: number
    sql: ${contracts_payable_deactivated} ;;
    drill_fields: [detail*, count_contracts_payable_deactivated]
  }

  measure: sum_gmv_amount_usd_by_issue_date {
    group_label: "GMV by Issue Date"
    label: "$ GMV by Issue Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_amount_usd_by_issue_date_m};;
    drill_fields: [detail*, sum_gmv_amount_usd_by_issue_date]
  }

  measure: sum_gmv_paid_amount_usd_by_issue_date {
    group_label: "GMV by Issue Date"
    label: "$ GMV Paid by Issue Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_paid_amount_usd_by_issue_date_m};;
    drill_fields: [detail*, sum_gmv_paid_amount_usd_by_issue_date]
  }

  measure: sum_gmv_processing_amount_usd_by_issue_date {
    group_label: "GMV by Issue Date"
    label: "$ GMV Processing by Issue Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_processing_amount_usd_by_issue_date_m};;
    drill_fields: [detail*, sum_gmv_processing_amount_usd_by_issue_date]
  }

  measure: sum_gmv_pending_amount_usd_by_issue_date {
    group_label: "GMV by Issue Date"
    label: "$ GMV Pending by Issue Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_pending_amount_usd_by_issue_date_m};;
    drill_fields: [detail*, sum_gmv_pending_amount_usd_by_issue_date]
  }

  measure: sum_gmv_open_amount_usd_by_issue_date {
    group_label: "GMV by Issue Date"
    label: "$ GMV Open by Issue Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_open_amount_usd_by_issue_date_m};;
    drill_fields: [detail*, sum_gmv_open_amount_usd_by_issue_date]
  }

  measure: sum_gmv_amount_usd_by_paid_date {
    group_label: "GMV by Paid Date"
    label: "$ GMV by Paid Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_amount_usd_by_paid_date_m};;
    drill_fields: [detail*, sum_gmv_amount_usd_by_paid_date]
  }

  measure: sum_gmv_paid_amount_usd_by_paid_date {
    group_label: "GMV by Paid Date"
    label: "$ GMV Paid by Paid Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_paid_amount_usd_by_paid_date_m};;
    drill_fields: [detail*, sum_gmv_paid_amount_usd_by_paid_date]
  }

  measure: sum_gmv_processing_amount_usd_by_paid_date {
    group_label: "GMV by Paid Date"
    label: "$ GMV Processing by Paid Date"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: number
    value_format_name: currency_value_format
    sql: ${gmv_processing_amount_usd_by_paid_date_m};;
    drill_fields: [detail*, sum_gmv_processing_amount_usd_by_paid_date]
  }

  measure: sum_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ SaaS Revenue"
    description: "Sum of total SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = SaaS Subscription."
    type: number
    value_format_name: currency_value_format
    sql: ${saas_revenue_usd_m};;
    drill_fields: [detail*, sum_saas_revenue_usd]
  }

  measure: sum_saas_revenue_deel_governed_usd {
    group_label: "Revenue"
    label: "$ SaaS Revenue - Deel Governed"
    type: number
    value_format_name: currency_value_format
    sql: ${saas_revenue_deel_governed_usd_m} ;;
    description: "Total amount of SaaS revenue for Deel governed revenue streams in USD (e.g. excluding PYSP, PYG). This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
  }

  measure: sum_service_revenue_usd {
    group_label: "Revenue"
    label: "$ Service Revenue"
    description: "Sum of total Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = Services."
    type: number
    value_format_name: currency_value_format
    sql: ${service_revenue_usd_m};;
    drill_fields: [detail*, sum_service_revenue_usd]
  }

  measure: sum_revenue_usd {
    group_label: "Revenue"
    label: "$ Revenue"
    description: "Sum of total revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
    type: number
    value_format_name: currency_value_format
    sql: ${revenue_usd_m};;
    drill_fields: [detail*, sum_revenue_usd]
  }

  measure: sum_arr_usd {
    group_label: "Revenue"
    label: "$ ARR"
    description: "Sum of total ARR recognized for an organization, revenue where is_recurring = true and multiplied by 12. If a reporting_month/quarter/year or the dynamic date granularity is selected, then the ARR is from latest complete month in the granularity selected. If no reporting/date granularity is selected, then defaults to last month.

    Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
    type: sum
    value_format_name: currency_value_format
    sql:
      {% if reporting_year._is_selected %}
        case when ${is_latest_complete_month_in_year} then ${arr_usd_dim} end
      {% elsif date_granularity_param._parameter_value == 'Yearly' and date_granularity_dynamic._is_selected %}
        case when ${is_latest_complete_month_in_year} then ${arr_usd_dim} end
      {% elsif reporting_quarter._is_selected %}
        case when ${is_latest_complete_month_in_quarter} then ${arr_usd_dim} end
      {% elsif date_granularity_param._parameter_value == 'Quarterly' and date_granularity_dynamic._is_selected %}
        case when ${is_latest_complete_month_in_quarter} then ${arr_usd_dim} end
      {% elsif reporting_month._is_selected %}
        ${arr_usd_dim}
      {% elsif date_granularity_param._parameter_value == 'Monthly' and date_granularity_dynamic._is_selected %}
        ${arr_usd_dim}
      {% elsif date_granularity_param._is_filtered == false and date_granularity_dynamic._is_selected %}
        ${arr_usd_dim}
      {% else %}
        -- default to last month
        case when ${TABLE}.reporting_month = date_trunc(month, current_date()) - interval '1 month' then ${arr_usd_dim} end
      {% endif %}
      ;;
    drill_fields: [detail*, sum_arr_usd]
  }

  measure: existing_business_revenue_usd_mom_pct {
    group_label: "Revenue"
    label: "% Change Existing Business Revenue - Month-over-Month"
    description: "Month-over-Month percentage change in Existing Business Revenue USD."
    type: number
    value_format_name: percent_1
    sql: ${existing_business_revenue_usd_mom} / nullif(${existing_business_revenue_usd} - ${existing_business_revenue_usd_mom}, 0) ;;
    drill_fields: [detail*, existing_business_revenue_usd, existing_business_revenue_usd_mom, existing_business_revenue_usd_mom_pct]
  }

  measure: existing_business_saas_revenue_usd_mom_pct {
    group_label: "Revenue"
    label: "% Change Existing Business SaaS Revenue - Month-over-Month"
    description: "Month-over-Month percentage change in Existing Business SaaS Revenue USD."
    type: number
    value_format_name: percent_1
    sql: ${existing_business_saas_revenue_usd_mom} / nullif(${existing_business_saas_revenue_usd} - ${existing_business_saas_revenue_usd_mom}, 0) ;;
    drill_fields: [detail*, existing_business_saas_revenue_usd, existing_business_saas_revenue_usd_mom, existing_business_saas_revenue_usd_mom_pct]
  }

  measure: count_distinct_organizations_generating_revenue {
    group_label: "Organizations"
    label: "# Organizations w/ Revenue"
    description: "Distinct count of organizations that had at least one contract generating revenue in the user-defined time period"
    filters: [is_organization_generating_revenue_monthly: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_generating_revenue, count_contracts_generating_revenue, sum_revenue_usd]
  }

  measure: count_contracts_generating_revenue {
    group_label: "Contracts"
    label: "# Contracts w/ Revenue"
    description: "Sum of contracts that generated revenue above $0 in a given month"
    type: number
    sql: case when ${has_product} then ${contracts_generating_revenue_non_additive}
      else ${fact_organization_monthly.contracts_generating_revenue} end ;;
    drill_fields: [detail*, count_contracts_generating_revenue, sum_revenue_usd]
  }

  measure: count_distinct_organizations_active {
    group_label: "Organizations"
    label: "# Organizations Active"
    description: "Distinct count of organizations that are active in the user-defined time period, meaning the organization had either SaaS revenue, Service Revenue, or Contracts Active above 0 in that period"
    filters: [is_organization_active_monthly: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_active]
  }

  measure: count_distinct_organizations_payable {
    group_label: "Organizations"
    label: "# Organizations Payable"
    description: "Distinct count of organizations that are payable in the user-defined time period, meaning the organization has issued invoices in that period"
    filters: [is_organization_payable_monthly: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_payable]
  }

  measure: count_distinct_organizations_new {
    group_label: "Organizations"
    label: "# Organizations New"
    description: "Distinct count of organizations that are new in the user-defined time period, meaning the organization has issued invoices with a line-item where revenue_type = 'SAAS_Subscription' in that period"
    filters: [is_organization_new: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_new]
  }

  measure: count_distinct_organizations_cross_sell {
    group_label: "Organizations"
    label: "# Organizations Cross-Sell"
    description: "Distinct count of organizations that are cross in the user-defined time period, meaning that Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    filters: [is_organization_cross_sell: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_new]
  }

  measure: count_distinct_organizations_gen_saas_service_revenue {
    group_label: "Organizations"
    label: "# Organizations w/ SaaS or Service Revenue"
    description: "Distinct count of organizations that generated SaaS revenue or Service Revenue in the user-defined time period"
    type: count_distinct
    filters: [is_organization_generating_saas_service_revenue_monthly: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_gen_saas_service_revenue]
  }

  measure: count_distinct_organizations_w_contracts_payable {
    group_label: "Organizations"
    label: "# Organizations w/ Contracts Payable"
    description: "Distinct count of organizations that had at least one contract with an issued/payable invoice in the user-defined time period"
    type: count_distinct
    filters: [has_contracts_payable_monthly: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_w_contracts_payable]
  }

  measure: count_distinct_organizations_w_contracts_payable_new {
    group_label: "Organizations"
    label: "# Organizations w/ New Contracts Payable"
    description: "Distinct count of organizations that had at least one contract with an issued/payable invoice for the first time EVER in the user-defined time period"
    type: count_distinct
    filters: [has_contracts_payable_new_monthly: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_w_contracts_payable_new]
  }

  measure: count_organizations_golden {
    group_label: "Golden Deel"
    label: "# Organizations Golden"
    description: "Count of Golden Organizations at EOM in a month"
    type: number
    hidden: yes
    sql: case when ${has_product} then ${fact_organization_monthly.organizations_golden_m}
      else ${fact_organization_monthly.organizations_golden_m} end;;
    drill_fields: [detail*, fact_organization_monthly.is_organization_golden, count_distinct_organizations_payable]
  }

  # Retention Sums
  measure: sum_saas_revenue_usd_0m {
    group_label: "Retention"
    label: "$ SaaS Revenue 0m"
    type: number
    sql: case when ${has_product} then ${saas_revenue_usd_0m_m}
      else ${fact_organization_monthly.saas_revenue_usd_0m_m} end ;;
    description: "Sum of saas revenue at the start of a period"
  }

  measure: sum_saas_revenue_usd_12m {
    group_label: "Retention"
    label: "$ SaaS Revenue 12m"
    type: number
    sql: case when ${has_product} then ${saas_revenue_usd_12m_m}
      else ${fact_organization_monthly.saas_revenue_usd_12m_m} end ;;
    description: "Sum of saas revenue at the end of the period"
  }

  measure: sum_least_saas_revenue_usd_0m_12m {
    group_label: "Retention"
    label: "$ Least SaaS Revenue 0m 12m"
    type: number
    sql: case when ${has_product} then ${least_saas_revenue_usd_0m_12m_m}
      else ${fact_organization_monthly.least_saas_revenue_usd_0m_12m_m} end ;;
    description: "Sum of least saas revenue between the start and end of the period. Relevant for GRR calculation"
  }

  measure: mrr_expanded_yoy {
    group_label: "Retention"
    label: "$ MRR Expanded YoY"
    description: "Sum of total MRR expanded from existing products on a 12-month window"
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_expanded_yoy_non_additive}
    else ${fact_organization_monthly.mrr_expanded_yoy} end ;;
  }

  measure: mrr_contracted_yoy {
    group_label: "Retention"
    label: "$ MRR Contracted YoY"
    description: "Sum of total MRR Contracted from existing products on a 12-month window"
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_contracted_yoy_non_additive}
    else ${fact_organization_monthly.mrr_contracted_yoy} end ;;
  }

  measure: mrr_churned_yoy {
    group_label: "Retention"
    label: "$ MRR Churned YoY"
    description: "Sum of total MRR Churned from organizations that were generating SaaS revenue 12 months before "
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_churned_yoy_non_additive}
    else ${fact_organization_monthly.mrr_churned_yoy} end ;;
  }

  measure: mrr_cross_sell_yoy {
    group_label: "Retention"
    label: "$ MRR Cross-Sell YoY"
    description: "Sum of total MRR increased from new products on existing clients on a 12-month window. Will be empty if Product or Business Unit is selected/filtered."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then null
    else ${fact_organization_monthly.mrr_cross_sell_yoy} end ;;
  }

  measure: mrr_new_mom {
    group_label: "Retention"
    label: "$ MRR New MoM"
    description: "Sum of total MRR gained from new business, reflecting revenue from new SaaS orgs/products compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_new_mom_non_additive}
    else ${fact_organization_monthly.mrr_new_mom} end ;;
  }

  measure: mrr_expanded_mom {
    group_label: "Retention"
    label: "$ MRR Expanded MoM"
    description: "Sum of total MRR expansion among existing customers compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_expanded_mom_non_additive}
    else ${fact_organization_monthly.mrr_expanded_mom} end ;;
  }

  measure: mrr_contracted_mom {
    group_label: "Retention"
    label: "$ MRR Contracted MoM"
    description: "Sum of total MRR reduction from current customers compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_contracted_mom_non_additive}
    else ${fact_organization_monthly.mrr_contracted_mom} end ;;
  }

  measure: mrr_at_risk_mom {
    group_label: "Retention"
    label: "$ MRR at Risk MoM"
    description: "Sum of total MRR flagged as at risk, indicating revenue from orgs at risk compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_at_risk_mom_non_additive}
    else ${fact_organization_monthly.mrr_at_risk_mom} end ;;
  }

  measure: mrr_returned_mom {
    group_label: "Retention"
    label: "$ MRR Returned MoM"
    description: "Sum of total MRR returned, reflecting revenue from organizations that returned to active SaaS this month after previously being at risk."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_returned_mom_non_additive}
    else ${fact_organization_monthly.mrr_returned_mom} end ;;
  }

  measure: mrr_won_back_mom {
    group_label: "Retention"
    label: "$ MRR Won Back MoM"
    description: "Sum of total MRR regained from won-back organizations, compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_won_back_mom_non_additive}
    else ${fact_organization_monthly.mrr_won_back_mom} end ;;
  }

  measure: mrr_churned_mom {
    group_label: "Retention"
    label: "$ MRR Churned MoM"
    description: "Sum of MRR lost due to organizations/products churned, compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_churned_mom_non_additive}
    else ${fact_organization_monthly.mrr_churned_mom} end ;;
  }


  # Order Forms

  measure: new_commit_acv {
    group_label: "Order Forms"
    label: "$ New Commit ACV"
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${new_commit_acv_non_additive}
      else ${fact_organization_monthly.new_commit_acv} end ;;
  }

  measure: renewal_acv {
    group_label: "Order Forms"
    label: "$ Renewal ACV"
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${renewal_acv_non_additive}
      else ${fact_organization_monthly.renewal_acv} end ;;
  }


  # Retention Ratios

  measure: net_revenue_retention {
    group_label: "Retention"
    label: "% NRR"
    type: number
    sql: ${sum_saas_revenue_usd_0m} / nullif(${sum_saas_revenue_usd_12m}, 0)  ;;
    description: "Net revenue retention (NRR) is calculated by comparing the saas revenue at the start of a period with the saas revenue at the end of that period. As our standard version, we use a 12-month window for comparison."
    value_format_name: percent_1
  }

  measure: gross_revenue_retention {
    group_label: "Retention"
    label: "% GRR"
    type: number
    sql: ${sum_least_saas_revenue_usd_0m_12m} / nullif(${sum_saas_revenue_usd_12m}, 0)  ;;
    description: "Gross retention rate (GRR) is calculated by dividing the amount of SaaS revenue retained from existing customers over a specific period by the total SaaS revenue at the start of that period, excluding any upsells or expansions. As our standard version, we use a 12-month window for comparison."
    value_format_name: percent_1
  }

  measure: perc_mrr_expanded_yoy {
    group_label: "Retention"
    label: "% MRR Expanded YoY"
    type: number
    sql: ${mrr_expanded_yoy} / ${sum_saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to Expansion of existing products"
    value_format_name: percent_1
  }

  measure: perc_mrr_contracted_yoy {
    group_label: "Retention"
    label: "% MRR Contracted YoY"
    type: number
    sql: -${mrr_contracted_yoy} / ${sum_saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to Contraction of existing products"
    value_format_name: percent_1
  }

  measure: perc_mrr_churned_yoy {
    group_label: "Retention"
    label: "% MRR Churned YoY"
    type: number
    sql: -${mrr_churned_yoy} / ${sum_saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to Churned organizations"
    value_format_name: percent_1
  }

  measure: perc_mrr_cross_sell_yoy {
    group_label: "Retention"
    label: "% MRR Cross-Sell YoY"
    type: number
    sql: ${mrr_cross_sell_yoy} / ${sum_saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to new Products from existing organizations"
    value_format_name: percent_1
  }

  # Equity Product Metrics

  measure: count_distinct_organizations_w_equity_integration_active {
    type: count_distinct
    label: "# Organizations w/ Equity Integration"
    filters: [has_equity_integration_active_monthly_dim: "yes"]
    sql: ${organization_id} ;;
    description: "Count of organizations with any equity integration active in a given month"
    group_label: "Equity Product"
  }

  measure: count_distinct_organizations_w_eor_equity_enabled_as_direct_grant {
    type: count_distinct
    label: "# Organizations w/ EOR Equity as Direct Grant"
    filters: [is_eor_equity_enabled_as_direct_grant_monthly_dim: "yes"]
    sql: ${organization_id} ;;
    description: "Count of organizations where eor equity is enabled as direct grant on a given month"
    group_label: "Equity Product"
  }

  measure: count_distinct_organizations_w_eor_equity_enabled_as_deel_grant {
    type: count_distinct
    label: "# Organizations w/ EOR Equity as Deel Grant"
    filters: [is_eor_equity_enabled_as_deel_grant_monthly_dim: "yes"]
    sql: ${organization_id} ;;
    description: "Count of organizations where eor equity is enabled as Deel grant on a given month"
    group_label: "Equity Product"
  }

  measure: count_distinct_organizations_w_eor_equity_enabled {
    type: count_distinct
    label: "# Organizations w/ EOR Equity"
    filters: [is_eor_equity_enabled_monthly_dim: "yes"]
    sql: ${organization_id} ;;
    description: "Count of organizations where eor equity is enabled on a given month"
    group_label: "Equity Product"
  }

# Connectivity Product Metrics

  measure: count_distinct_organizations_w_active_deel_integration {
    type: count_distinct
    label: "# Organizations w/ Active Deel Integration"
    filters: [count_active_deel_integrations: ">0"]
    sql: ${organization_id} ;;
    description: "Count of organizations with an active Deel-built integration in a given month"
    group_label: "Connectivity Product"
  }

  measure: count_distinct_organizations_w_active_partner_integration {
    type: count_distinct
    label: "# Organizations w/ Active Partner Integration"
    filters: [count_active_deel_integrations: ">0"]
    sql: ${organization_id} ;;
    description: "Count of organizations with an active Partner-built integration in a given month"
    group_label: "Connectivity Product"
  }

  measure: count_distinct_organizations_w_active_api_usage {
    type: count_distinct
    label: "# Organizations w/ Active API Usage"
    filters: [has_active_api_usage: "yes"]
    sql: ${organization_id} ;;
    description: "Count of organizations with an active Deel API usage in a given month"
    group_label: "Connectivity Product"
  }

  measure: count_distinct_organizations_w_active_ai_usage {
    type: count_distinct
    label: "# Organizations w/ Active AI Usage"
    filters: [has_active_ai_usage: "yes"]
    sql: ${organization_id} ;;
    description: "Count of organizations with an active Deel AI usage in a given month"
    group_label: "Connectivity Product"
  }

  measure: sum_api_gmv_amount_usd {
    group_label: "Connectivity Product"
    label: "$ GMV by Deel API"
    description: "The total transaction value processed by Deel API for an organization in a given month."
    type: max
    value_format_name: currency_value_format
    sql: ${api_gmv_usd} ;;
    drill_fields: [detail*, api_gmv_usd]
  }

  measure: count_total_active_deel_integrations {
    group_label: "Connectivity Product"
    label: "Active Deel Integrations"
    description: "Count of active Deel-built integrations for an organization in a given month."
    type: max
    sql: ${count_active_deel_integrations} ;;
    drill_fields: [detail*, count_total_active_deel_integrations]
  }

  measure: count_total_active_partner_integrations {
    group_label: "Connectivity Product"
    label: "Active Partner Integrations"
    description: "Count of active Partner-built integrations for an organization in a given month."
    type: max
    sql: ${count_active_partner_integrations} ;;
    drill_fields: [detail*, count_total_active_partner_integrations]
  }

  measure: count_total_api_requests {
    group_label: "Connectivity Product"
    label: "API Requests"
    description: "Count of API requests for an organization in a given month."
    type: max
    sql: ${count_api_requests} ;;
    drill_fields: [detail*, count_api_requests]
  }

  measure: count_webhook_subscriptions {
    group_label: "Connectivity Product"
    label: "Webhook Subscriptions"
    description: "Count of webhook subscriptions for an organization in a given month."
    type: max
    sql: ${count_webhook_subs} ;;
    drill_fields: [detail*, count_webhook_subs]
  }

# Non additive measures   ((product_selection._parameter_value == "'Business Unit'" or product_selection._parameter_value == "'Primary Product'")

  measure: opportunities_won {
    group_label: "Opportunities - Won"
    label: "# Opportunities Won"
    type: number
    sql: case when ${has_product} then ${opportunities_won_non_additive}
      else ${fact_organization_monthly.opportunities_won} end ;;
    description: "Number of Won opportunities"
  }

  measure: opportunities_decided {
    group_label: "Opportunities - Won"
    type: number
    hidden: yes
    sql: case when ${has_product} then ${opportunities_decided_non_additive}
      else ${fact_organization_monthly.opportunities_decided} end ;;
    description: "Number of decided opportunities"
  }

  measure: opportunities_new_logo_decided {
    group_label: "Opportunities - Won"
    type: number
    hidden: yes
    sql: case when ${has_product} then ${opportunities_new_logo_decided_non_additive}
      else ${fact_organization_monthly.opportunities_new_logo_decided} end ;;
    description: "Number of new business opportunities"
  }

  measure: opportunities_expansion_decided {
    group_label: "Opportunities - Won"
    type: number
    hidden: yes
    sql: case when ${has_product} then ${opportunities_expansion_decided_non_additive}
      else ${fact_organization_monthly.opportunities_expansion_decided} end ;;
    description: "Number of new business opportunities"
  }

  measure: opportunities_cross_sell_decided {
    group_label: "Opportunities - Won"
    type: number
    hidden: yes
    sql: case when ${has_product} then ${opportunities_cross_sell_decided_non_additive}
      else ${fact_organization_monthly.opportunities_cross_sell_decided} end ;;
    description: "Number of decided new business opportunities"
  }

  measure: opportunities_cross_sell_won {
    group_label: "Opportunities - Won"
    label: "# xSell Opps Won"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_won_non_additive}
      else ${fact_organization_monthly.opportunities_cross_sell_won} end ;;
    description: "Number of Won Cross-Sell opportunities"
  }

  measure: opportunities_new_logo_won {
    group_label: "Opportunities - Won"
    label: "# NewBiz Opps Won"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_won_non_additive}
      else ${fact_organization_monthly.opportunities_new_logo_won} end ;;
    description: "Number of New Business opportunities that have been Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_expansion_won {
    group_label: "Opportunities - Won"
    label: "# Expansion Opps Won"
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_won_non_additive}
      else ${fact_organization_monthly.opportunities_expansion_won} end ;;
    description: "Number of Expansion opportunities that have been Won. Expansion in this context means that the account has had a previous
    Won opportunity for the same primary product   "
  }

  measure: orgs_churning_end_of_month_orgs_above_500_usd {
    group_label: "Retention"
    label: "# Churned Orgs (> $500)"
    type: number
    sql: case when ${has_product} then ${products_churning_end_of_month_orgs_above_500_usd}
      else ${fact_organization_monthly.orgs_churning_end_of_month_orgs_above_500_usd} end ;;
    description: "The number of orgs which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_active_start_of_month_orgs_above_500_usd {
    type: number
    hidden: yes
    sql: case when ${has_product} then ${products_active_start_of_month_orgs_above_500_usd}
      else ${fact_organization_monthly.orgs_active_start_of_month_orgs_above_500_usd} end ;;
    description: "The number of products which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    type: number
    hidden: yes
    sql: case when ${has_product} then ${products_churned_end_of_month_after_active_12m_orgs_above_500_usd}
      else ${fact_organization_monthly.orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd} end ;;
    description: "The number of products lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_active_12m_orgs_above_500_usd {
    type: number
    hidden: yes
    sql: case when ${has_product} then ${products_active_12m_orgs_above_500_usd}
      else ${fact_organization_monthly.orgs_active_12m_orgs_above_500_usd} end ;;
    description: "The number of products which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_churned_in_next_12m_orgs_above_500_usd {
    type: number
    hidden: yes
    sql: case when ${has_product} then ${products_churned_in_next_12m_orgs_above_500_usd}
      else ${fact_organization_monthly.orgs_churned_in_next_12m_orgs_above_500_usd} end ;;
    description: "The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_won_back_in_next_12m_orgs_above_500_usd {
    type: number
    hidden: yes
    sql: case when ${has_product} then ${products_won_back_in_next_12m_orgs_above_500_usd}
      else ${fact_organization_monthly.orgs_won_back_in_next_12m_orgs_above_500_usd} end ;;
    description: "The number of products which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }


  measure: opportunity_win_rate {
    group_label: "Opp Pipeline Ratios"
    label: "% Opportunity Win Rate"
    type: number
    sql: ${opportunities_won} / nullif(${opportunities_decided}, 0)  ;;
    description: "% of decided opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_new_logo_win_rate {
    group_label: "Opp Pipeline Ratios"
    label: "% NewBiz Win Rate"
    type: number
    sql: ${opportunities_new_logo_won} / nullif(${opportunities_new_logo_decided}, 0)  ;;
    description: "% of decided New Business opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_expansion_win_rate {
    group_label: "Opp Pipeline Ratios"
    label: "% Expansion Win Rate"
    type: number
    sql: ${opportunities_expansion_won} / nullif(${opportunities_expansion_decided}, 0)  ;;
    description: "% of decided Expansion opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_cross_sell_win_rate {
    group_label: "Opp Pipeline Ratios"
    label: "% x-Sell Win Rate"
    type: number
    sql: ${opportunities_cross_sell_won} / nullif(${opportunities_cross_sell_decided}, 0)  ;;
    description: "% of decided Cross Sell opportunities that were won"
    value_format_name: percent_1
  }

  measure: sum_expected_mrr_won {
    group_label: "Opportunities - Won"
    label: "$ Expected MRR Won"
    type: number
    sql: ${expected_mrr_won_non_additive} ;;
  }

  measure: sum_expected_employees_won {
    group_label: "Opportunities - Won"
    label: "$ Expected Employees Won"
    type: number
    sql: ${line_item_quantity_won_non_additive} ;;
  }

  measure: churn_mom {
    group_label: "Retention"
    label: "% Churn - Month-over-month (Customers above $500)"
    type: number
    sql: ${orgs_churning_end_of_month_orgs_above_500_usd} / nullif(${orgs_active_start_of_month_orgs_above_500_usd}, 0) ;;
    description: " Month-over-month (MoM) churn is calculated by dividing the number of customers lost during a month by the number of customers at the start of that month. Churn = the most recent SaaS revenue is prior to 2 months from the current month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: churn_yoy {
    group_label: "Retention"
    label: "% Churn - Year-over-year (Customers above $500)"
    type: number
    sql: ${orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd} / nullif(${orgs_active_12m_orgs_above_500_usd}, 0) ;;
    description: "Year-over-year (YoY) churn is calculated by dividing the number of customers lost over the year (given the same set of customers) by the number of customers at the start of the year. Churn = the most recent SaaS revenue is prior to 2 months from the current month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: churn_definitive {
    group_label: "Retention"
    label: "% Churn - Definitive (Customers above $500)"
    type: number
    sql: iff(max(${month_diff_reporting_month_to_current_month}) >12, ${orgs_churned_in_next_12m_orgs_above_500_usd} / nullif(${orgs_active_start_of_month_orgs_above_500_usd},0), null) ;;
    description: "Definitive churn is calculated by dividing the number of customers lost during the reporting month and who have remained churned in the next 12 months, by the number of customers at the start of the month. Churn = the most recent SaaS revenue is prior to 2 months from the current month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: win_back_rate {
    group_label: "Retention"
    label: "% Win-Back Rate (Customers above $500)"
    type: number
    sql: iff(max(${month_diff_reporting_month_to_current_month}) >12, ${orgs_won_back_in_next_12m_orgs_above_500_usd}/nullif(${orgs_churning_end_of_month_orgs_above_500_usd},0), null) ;;
    description: "The win-back rate is calculated by dividing the number of customers lost during the reporting month and who are won back in the next 12 months, by the number of customers lost during the reporting month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: count_distinct_organizations_multi_product {
    type: count_distinct
    hidden: no
    label: "# Organizations Multi-Product"
    group_label: "Organizations"
    view_label: ">> Core Monthly KPIs - by Org / BU / Product"
    sql: ${organization_id} ;;
    filters: [
      fact_organization_monthly.products_w_saas_revenue: ">1",
      is_organization_generating_saas_service_revenue_monthly: "Yes"
    ]
  }

  measure: count_distinct_organizations_multi_product_non_core {
    type: count_distinct
    hidden: no
    label: "# Organizations Multi-Product w/ Non Core"
    group_label: "Organizations"
    view_label: ">> Core Monthly KPIs - by Org / BU / Product"
    sql: ${organization_id} ;;
    filters: [
      fact_organization_monthly.products_w_saas_revenue: ">1",
      fact_organization_monthly.non_core_products_w_saas_revenue: ">0",
      is_organization_generating_saas_service_revenue_monthly: "Yes"
    ]
  }

  measure: perc_organizations_multi_product {
    group_label: "Organizations"
    type:  number
    label: "% Organizations Multi-Product"
    sql: ${count_distinct_organizations_multi_product} / nullif(${count_distinct_organizations_gen_saas_service_revenue}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_organizations_multi_product_w_non_core {
    group_label: "Organizations"
    type:  number
    label: "% Organizations Multi-Product w/ Non Core"
    sql: ${count_distinct_organizations_multi_product_non_core} / nullif(${count_distinct_organizations_gen_saas_service_revenue}, 0) ;;
    value_format_name: percent_1
  }
#}

##################
#---- Parameter ----#
##################
#{

  parameter: date_granularity_param {
    type: unquoted
    allowed_value: {value: "Daily"}
    allowed_value: {value: "Weekly"}
    allowed_value: {value: "Monthly"}
    allowed_value: {value: "Quarterly"}
    allowed_value: {value: "Yearly"}
  }

#}


##################
#---- Dynamic Behavior ----#
##################
#{

  dimension: date_granularity_dynamic {
    group_label: "Dynamic Dimensions"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label: "{%
    if date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Yearly' %}Years{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Monthly' %}Months{%
    else %}Date Granularity Dynamic{%
    endif %}"
    sql:
    {% if date_granularity_param._parameter_value == 'Monthly' %}
      ${reporting_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${reporting_quarter}
    {% elsif date_granularity_param._parameter_value == 'Yearly' %}
      ${reporting_year}
    {% else %}
      ${reporting_month}
    {% endif %} ;;
  }

#}

}
