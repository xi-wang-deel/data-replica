view: rpt_cs_onboarding_readiness {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_success.rpt_cs_onboarding_readiness
   -- if prod -- analytics.rpt_success.rpt_cs_onboarding_readiness
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:02/28/25;;
## Updated date:02/28/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, consisting of Success Plan ID & Success Plan Product."
  }

  dimension: organization_id {
    group_label: "Identifiers"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization ID extracted from the GS company"
  }

  dimension: success_plan_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS unique ID for the success plan object."
  }

  dimension: entity_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: cor_opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.cor_opportunity_line_item_id ;;
    description: "Opportunity Line Item ID for a COR (shield) product."
  }

  dimension: eor_opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.eor_opportunity_line_item_id ;;
    description: "Opportunity Line Item ID for an EOR product."
  }

  dimension: gp_opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.gp_opportunity_line_item_id ;;
    description: "Opportunity Line Item ID for a GP product."
  }

  dimension: ic_opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.ic_opportunity_line_item_id ;;
    description: "Opportunity Line Item ID for an IC product."
  }

  dimension: peo_opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.peo_opportunity_line_item_id ;;
    description: "Opportunity Line Item ID for a PEO product."
  }

  dimension: usp_opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.usp_opportunity_line_item_id ;;
    description: "Opportunity Line Item ID for a USP product."
  }

  dimension: opportunity_line_item_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.opportunity_line_item_id ;;
    description: "Opportunity Line Item ID corresponding to the product on this record (this field will pick one of the 6 product-specific Opportunity Line Item IDs accordingly)."
  }

  dimension: opportunity_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Opportunity Line Item ID corresponding to the product on this record (this field will pick one of the 6 product-specific Opportunity Line Item IDs accordingly)."
  }

  dimension: onboarding_project_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.onboarding_project_id ;;
    description: "Onboarding Project ID for the Success Plan."
  }

  dimension: ao_segment {
    group_label: "Dimension Strings"
    type: string
    sql: ${TABLE}.ao_segment ;;
    description: "The segment (segment_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: success_plan_product {
    group_label: "Dimension Strings"
    type: string
    sql: ${TABLE}.success_plan_product ;;
    description: "Success plan product - extracted from the product specific fields, such as sales_price_cpq_peo. It is not available for each success plan."
  }

  dimension: success_plan_type {
    group_label: "Dimension Strings"
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Name of the picklist object"
  }

  dimension: success_plan_status {
    group_label: "Dimension Strings"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Name of the picklist object"
  }

  dimension: missing_data_details {
    group_label: "Dimension Strings"
    type: string
    sql: ${TABLE}.missing_data_details ;;
    description: "This field indicates which data points are missing in order for the record to be considered 'complete' (related to the is_data_available flag)."
  }

  dimension_group: onboarding {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.onboarding_date ;;
    description: "The date when the opportunity was converted to Onboarding Stage"
  }

  dimension_group: success_plan_created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.success_plan_created_date ;;
    description: "Creation date of the success plan"
  }

  dimension_group: employee_onboarding_step_completion {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employee_onboarding_step_completion_date ;;
    description: "Date when the client onboarded their employee(s):
    * COR / Shield: Earliest Start Date of the organization's first shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
    * EOR: Earliest Start Date of the organization's first EOR contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
    * GP: Date when the client added employees.
    * IC: Earliest Start Date of the organization's first non-shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
    * PEO: Date when the client added employees.
    * USP: Date when the client added employees."
  }

  dimension_group: client_ready {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_ready_date ;;
    description: "Date from which the client is considered ready to be onboarded:
    * COR / Shield: Earliest Creation Date of the organization's first shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
    * EOR: Earliest Creation Date of the organization's first EOR contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
    * GP: Date when the organization uploaded the documents required for onboarding.
    * IC: Earliest Creation Date of the organization's first non-shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
    * PEO: Date when an OBM was assigned to the Onboarding Project.
    * USP: Date when the organization uploaded the documents required for onboarding."
  }

  dimension_group: client_ready_deadline_of_gld {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_ready_deadline_date_of_gld ;;
    description: "Deadline date for the client to be ready to be onboarded, based on the OF Expected Go-Live Date - is the client is not ready by this date, the Onboarding teams should not be held accountable for any eventual onboarding delays:
    * COR / Shield: 5 days prior to the OF Expected Go-Live Date.
    * EOR: 5 days prior to the OF Expected Go-Live Date.
    * GP: 10 days prior to the OF Expected Go-Live Date (or 40, in case of a specialized success plan - see is_specialized_gp flag).
    * IC: 5 days prior to the OF Expected Go-Live Date.
    * PEO: 30 days prior to the OF Expected Go-Live Date (or 30 business days in case the Success Plan also includes benefits).
    * USP: 15 days prior to the OF Expected Go-Live Date."
  }

  dimension_group: client_ready_deadline_current_gld {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_ready_deadline_date_current_gld ;;
    description: "Deadline date for the client to be ready to be onboarded, based on the Current Expected Go-Live Date - is the client is not ready by this date, the Onboarding teams should not be held accountable for any eventual onboarding delays:
    * COR / Shield: 5 days prior to the Current Expected Go-Live Date.
    * EOR: 5 days prior to the Current Expected Go-Live Date.
    * GP: 10 days prior to the Current Expected Go-Live Date (or 40, in case of a specialized success plan - see is_specialized_gp flag).
    * IC: 5 days prior to the Current Expected Go-Live Date.
    * PEO: 30 days prior to the Current Expected Go-Live Date (or 30 business days in case the Success Plan also includes benefits).
    * USP: 15 days prior to the Current Expected Go-Live Date."
  }

  dimension_group: client_ready_deadline_target_gld {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_ready_deadline_date_target_gld ;;
    description: "Deadline date for the client to be ready to be onboarded, based on the Target Go-Live Date - is the client is not ready by this date, the Onboarding teams should not be held accountable for any eventual onboarding delays:
    * COR / Shield: 5 days prior to the Target Go-Live Date.
    * EOR: 5 days prior to the Target Go-Live Date.
    * GP: 10 days prior to the Target Go-Live Date (or 40, in case of a specialized success plan - see is_specialized_gp flag).
    * IC: 5 days prior to the Target Go-Live Date.
    * PEO: 30 days prior to the Target Go-Live Date (or 30 business days in case the Success Plan also includes benefits).
    * USP: 15 days prior to the Target Go-Live Date."
  }

  dimension_group: order_form_signed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.order_form_signed_date ;;
    description: "Order Form signature date. Defined when DealRoom Status moves to `won`."
  }

  dimension_group: order_form_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.order_form_start_date ;;
    description: "The first date for which the deal is active"
  }

  dimension_group: of_expected_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.of_expected_go_live_date ;;
    description: "Go-live date Sales committed to within the Order Form."
  }

  dimension_group: current_expected_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.current_expected_go_live_date ;;
    description: "Current expected go-live date of the success plan."
  }

  dimension_group: target_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.target_go_live_date ;;
    description: "Confirmed Target Go-live Date by Onboarding Team at the start of a project."
  }

  dimension_group: success_plan_due {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.success_plan_due_date ;;
    description: "The due date of a success plan"
  }

  dimension_group: actual_go_live_corrected {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.actual_go_live_date_corrected ;;
    description: "This date represents the end of the implementation (and depends on the project type)."
  }

  dimension_group: gp_upload_documents_step {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.gp_upload_documents_step_date ;;
    description: "Step completion Timestamp"
  }

  dimension: is_fake_entity_id {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_fake_entity_id ;;
    description: "Flag that determines whether or not the entity ID associated with the Success Plan is fake."
  }

  dimension: is_specialized_gp {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_specialized_gp ;;
    description: "Flag that determines whether or not the GP Success Plan is specialized:
    * Account Owner Segment is 'ENT'
    or
    * Account Owner Segment in ('MM', 'SMB') and Sales Expected First Pay Cycle Quantity > 30"
  }

  dimension: is_data_complete {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_data_complete ;;
    description: "Flag that determines whether or not the record can be considered complete from a data availability standpoint - in order to be considered complete, the record must:
    * Have an Entity ID, if the product is GP, PEO or USP
    * Have a OF Expected Go-Live Date"
    html:
    {% if value == 'No' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'Yes' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_onboarding_delayed {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_onboarding_delayed ;;
    description: "Depends on the success plan type, and returns TRUE if:
    * Core, IC, EOR & COR: Actual Go-Live Date (or Current Date, if it hasn't gone live yet) is more than 35 days beyond Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: Actual Go-Live Month (or Current Month, if it hasn't gone live yet) is later than Target Go-Live Month."
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_client_ready {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_client_ready ;;
    description: "Flag that determines whether or not the client is ready for onboarding (based on the existence or lack of a Client Ready Date)."
    html:
    {% if value == 'No' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'Yes' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_client_readiness_delay_of_gld {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_client_readiness_delay_of_gld ;;
    description: "Flag that determines whether or not the client's not ready for onboarding on time, based on the OF Expected Go-Live Date (comparison between Client Ready Date and Client Ready Deadline Date Sales GLD)."
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_client_readiness_delay_current_gld {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_client_readiness_delay_current_gld ;;
    description: "Flag that determines whether or not the client's not ready for onboarding on time, based on the Current Expected Go-Live Date (comparison between Client Ready Date and Client Ready Deadline Date Current GLD)."
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_client_readiness_delay_target_gld {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_client_readiness_delay_target_gld ;;
    description: "Flag that determines whether or not the client's not ready for onboarding on time, based on the Target Go-Live Date (comparison between Client Ready Date and Client Ready Deadline Date Target GLD)."
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_onboarding_before_order_form {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_onboarding_before_order_form ;;
    description: "Flag that determines whether or not the onboarding started before an order form was created (comparison between Onboarding Date and Order Form Signed Date)."
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: count_parallel_runs_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_parallel_runs ;;
    description: "Count of parallel runs associated with the opportunity line item."
    hidden: yes
  }

  dimension: count_cor_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_cor_contracts_created_within_first_cycle ;;
    description: "Count of shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_cor_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_cor_contracts_created ;;
    description: "Count of shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: count_eor_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_eor_contracts_created_within_first_cycle ;;
    description: "Count of EOR contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_eor_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_eor_contracts_created ;;
    description: "Count of EOR contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: count_ic_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_ic_contracts_created_within_first_cycle ;;
    description: "Count of non-shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_ic_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_ic_contracts_created ;;
    description: "Count of non-shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: count_gp_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_gp_contracts_created_within_first_cycle ;;
    description: "Count of GP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_gp_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_gp_contracts_created ;;
    description: "Count of GP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: count_peo_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_peo_contracts_created_within_first_cycle ;;
    description: "Count of PEO contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_peo_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_peo_contracts_created ;;
    description: "Count of PEO contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: count_usp_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_usp_contracts_created_within_first_cycle ;;
    description: "Count of USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_usp_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_usp_contracts_created ;;
    description: "Count of USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: count_total_contracts_created_within_first_cycle_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_total_contracts_created_within_first_cycle ;;
    description: "Count of total COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    hidden: yes
  }

  dimension: count_total_contracts_created_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.count_total_contracts_created ;;
    description: "Count of COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    hidden: yes
  }

  dimension: onboarding_days_of_gld_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.onboarding_days_of_gld ;;
    description: "Number of days between Onboarding Date and OF Expected Go-Live Date."
    hidden: yes
  }

  dimension: onboarding_days_current_gld_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.onboarding_days_current_gld ;;
    description: "Number of days between Onboarding Date and Current Expected Go-Live Date."
    hidden: yes
  }

  dimension: onboarding_days_target_gld_ {
    group_label: "Metrics"
    type: string
    sql: ${TABLE}.onboarding_days_target_gld ;;
    description: "Number of days between Onboarding Date and Target Go-Live Date."
    hidden: yes
  }
#}

}
