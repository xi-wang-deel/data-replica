view: unified_adjustments {
  sql_table_name:
   -- if dev -- dev_analytics.payments.unified_adjustments
   -- if prod -- analytics.payments.unified_adjustments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 01/15/25
## Updated date: 12/10/24
## Description: Table surfacing expense adjustments made on an invoice along with organization and team information

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      adjustments_id,
      contract_oid,
      contract_type,
      adjustment_status,
      adjustment_title,
      adjustment_type,
      adjustment_category_label,
      created_raw,
      reviewed_raw,
      original_currency,
      adjustment_amount,
      adjustment_amount_usd,
      is_last_verification_done_by_ai,
      ai_review_result,
      ai_reviewed_raw
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate Key - adjustments_id, amount, date_of_adjustment"
  }

  dimension: adjustments_id {
    group_label: "Adjustment Details"
    type: number
    sql: ${TABLE}.adjustments_id ;;
    description: "Sequential primary key for the table"
  }

  dimension: contract_oid {
    group_label: "Adjuster Details"
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: organization_id {
    group_label: "Adjuster Details"
    hidden: yes
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Id of an organization"
  }

  dimension: contract_type {
    group_label: "Adjuster Details"
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: adjustment_status {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_status ;;
    description: "Approval status of adjustment"
  }

  dimension: adjustment_title {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_title ;;
    description: "Title of adjustment, provided by user"
  }

  dimension: original_currency {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.original_currency ;;
    description: "Original currency of adjustment for when it was not the contract currency"
  }

  dimension: adjustment_category_label {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_category_label ;;
    description: "Name of the adjustment category"
  }

  dimension: category_group_label {
    group_label: "Adjustment Details"
    label: "Adjustment Category Group Label"
    type: string
    sql: ${TABLE}.category_group_label ;;
    description: "Name of the category group."
  }

  dimension: legal_company_name {
    group_label: "Adjuster Details"
    type: string
    sql: ${TABLE}.legal_company_name ;;
    description: "The legal name of the organization"
  }

  dimension: adjustment_amount {
    group_label: "Adjustment Details"
    type: number
    sql: ${TABLE}.original_currency_amount ;;
    description: "Amount in original currency of adjustment for when it was not the contract currency"
  }

  dimension: contract_currency_amount {
    group_label: "Adjustment Details"
    type: number
    sql: ${TABLE}.contract_currency_amount ;;
    description: "Amount of adjustment on contract currency"
  }

  dimension: integration_id {
    group_label: "Integration Details"
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "Reference to adjustment integration."
  }

  dimension: integration_name {
    group_label: "Integration Details"
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integration."
  }

  dimension: reviewer_profile_id {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.reviewer_profile_id ;;
    description: "Id of user profile that created this review. External reference to public.profile.id.
    In many cases we have more than one reviewer per adjustment ID. This means in our join to adjustments X reviews, we take the latest review record."
  }

  dimension: adjuster_profile_id {
    group_label: "Adjuster Details"
    type: number
    sql: ${TABLE}.adjuster_profile_id ;;
    description: "Reference to adjuster profile."
  }

  dimension: on_demand_payroll_id {
    group_label: "Adjustment Details"
    type: number
    sql: ${TABLE}.on_demand_payroll_id ;;
    description: "Id of ODP the adjustment belongs. Reference to one_demand_payroll.id"
  }

  dimension: last_verified_by_user_id {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.last_verified_by_user_id ;;
    description: "Latest record within verification table for user verifying adjustment."
  }

  dimension: adjustment_type {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_type ;;
    description: "Reference to the system name of the payroll report column."
  }

  dimension: country {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.country ;;
    description: "Country for which the adjustment was created."
  }

  dimension: payroll_verification_status {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.payroll_verification_status ;;
    description: "Payroll verification status for the adjustments."
  }

  dimension: last_verification_reason {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.last_verification_reason ;;
    description: "Latest record within verification table for verification reason."
  }

  dimension: last_verification_description {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.last_verification_description ;;
    description: "Latest record within verification table for verification description."
  }

  dimension: last_verification_escalation_reason {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.last_verification_escalation_reason ;;
    description: "Latest record within verification table for verification escalation reason."
  }

  dimension: last_verification_escalation_description {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.last_verification_escalation_description ;;
    description: "Latest record within verification table for escalation description."
  }

  dimension: last_verifier_email {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.last_verifier_email ;;
    description: "Latest record within verification table for last verifier email."
  }

  dimension: last_verification_status {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.last_verification_status ;;
    description: "Latest record within verification table for status."
  }

  dimension: decline_reason {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.decline_reason ;;
    description: "If adjustment_status = DENIED, it shows review reason."
  }

  dimension: review_status {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.review_status ;;
    description: "Indicates if this review is an approval or declining."
  }

  dimension: review_reason {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.review_reason ;;
    description: "Reason of review, used when declining."
  }

  dimension: adjustment_amount_usd {
    group_label: "Adjustment Details"
    type: number
    sql: ${TABLE}.adjustment_amount_usd ;;
    description: "Conversion of local currency to adjustment amount in USD using the created date = fx conversion date"
  }

  dimension: is_last_verification_done_by_ai {
    group_label: "Review Details"
    type: yesno
    sql: ${TABLE}.is_last_verification_done_by_ai ;;
    description: "True if last verification was done by AI"
  }

  dimension: ai_category_regulation_bopt_action {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.ai_category_regulation_bopt_action ;;
    description: "Category regulation BOPT action"
  }

  dimension: is_document_validated_by_ai {
    group_label: "Review Details"
    type: yesno
    sql: ${TABLE}.is_document_validated_by_ai ;;
    description: "True when document was validated by AI"
  }

  dimension: is_awaiting_1st_review {
    group_label: "Review Details"
    type: yesno
    sql: ${TABLE}.is_awaiting_1st_review ;;
    description: "True when adjustment is awaiting 1st review"
  }

  dimension: is_awaiting_2nd_review {
    group_label: "Review Details"
    type: yesno
    sql: ${TABLE}.is_awaiting_2nd_review ;;
    description: "True when adjustment is awaiting 2nd review"
  }

  dimension: is_bop_sla_breached {
    group_label: "Review Details"
    type: yesno
    sql: ${TABLE}.is_bop_sla_breached ;;
    description: "True if BOP SLA breached"
  }

  dimension: is_followup_review_sla_breached {
    group_label: "Review Details"
    type: yesno
    sql: ${TABLE}.is_followup_review_sla_breached ;;
    description: "True if followup review SLA breached"
  }

  dimension: adjustments_compliance_issues {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.adjustments_compliance_issues ;;
    description: "List aggregating the different types of compliance issues for the adjustment"
  }

  dimension: adjustments_ocr_issues {
    group_label: "Review Details"
    type: string
    sql: ${TABLE}.adjustments_ocr_issues ;;
    description: "List aggregating the different types of OCR issues for the adjustment"
  }

  dimension: hours_from_client_review_to_bop_verification_or_now {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.hours_from_client_review_to_bop_verification_or_now ;;
    value_format_name: duration_hours
    description: "Time from review creation to the first BOP verification. If first BOP verification hasn't happened yet but adjustment is in progress, time is calculated using the current timestamp instead of the review creation time"
  }

  dimension: hours_from_client_review_to_approval_or_now {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.hours_from_client_review_to_approval_or_now ;;
    value_format_name: duration_hours
    description: "Time from review creation to the first approval. If approval hasn't happened yet but adjustment is in progress, time is calculated using the current timestamp instead of the review creation time"
  }

  dimension: hours_from_client_review_to_first_bop_verification {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.hours_from_client_review_to_first_bop_verification ;;
    value_format_name: duration_hours
    description: "Time from review creation to the first BOP verification"
  }

  dimension: hours_from_client_review_to_last_bop_verification {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.hours_from_client_review_to_last_bop_verification ;;
    value_format_name: duration_hours
    description: "Time from review creation to the last BOP verification"
  }

  dimension: hours_from_ready_to_followup_review_to_approval_or_now {
    group_label: "Review Details"
    type: number
    sql: ${TABLE}.hours_from_ready_to_followup_review_to_approval_or_now ;;
    value_format_name: duration_hours
    description: "Time from ready to followup review to approval or now"
  }

  dimension: deel_adjustment_category_id {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.deel_adjustment_category_id ;;
    description: "Reference to deel adjustment category when creating custom categories"
  }

  dimension: ai_review_result {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.ai_review_result ;;
    description: "Status of adjustment after validation by AI"
  }

  dimension: is_compliance_check_executed {
    group_label: "Adjustment Details"
    type: yesno
    sql: ${TABLE}.is_compliance_check_executed ;;
    description: "Indicates whether the compliance check has already been executed for the adjustment"
  }

  dimension: adjustment_group_id {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_group_id ;;
    description: "Id of group the adjustment belongs"
  }

  dimension: adjustment_group_name {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_group_name ;;
    description: "Name of the expense group"
  }

  dimension: adjustment_group_reason {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_group_reason ;;
    description: "Reason of the expense group"
  }

  dimension: adjustment_group_type {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_group_type ;;
    description: "Type of the expense group"
  }

  dimension: count_adjustment_attachments {
    group_label: "Adjustment Details"
    type: number
    sql: ${TABLE}.count_adjustment_attachments ;;
    description: "The number of adjustment attachments (documents)"
  }

  dimension_group: created {
    group_label: "Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the adjustment was created"
  }

  dimension_group: updated {
    group_label: "Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the adjustment was updated"
  }

  dimension_group: adjustment {
    group_label: "Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.adjustment_at ;;
    description: "Timestamp provided by user for when the adjustment happened"
  }

  dimension_group: last_verified {
    group_label: "Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_verified_at ;;
    description: "Latest record within verification table for verified date"
  }

  dimension_group: reviewed {
    group_label: "Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reviewed_at ;;
    description: "Timestamp of when the adjustment was reviewed"
  }

  dimension_group: ai_reviewed {
    group_label: "Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ai_reviewed_at ;;
    description: "Timestamp of when the adjustment was reviewed by AI"
  }

  dimension: adjustment_request_oid {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.adjustment_request_oid ;;
    description: "Unique public uuid identifier"
  }

  dimension: prm_expense_link {
    group_label: "Adjustment Details"
    type: string
    sql: ${TABLE}.prm_expense_link ;;
    description: "Link to the expense on the PRM portal"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
