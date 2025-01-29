include: "../base/unified_adjustments.view.lkml"

view: +unified_adjustments {


##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 05/21/24
## Updated date: 12/10/24
## Description: Table surfacing expense adjustments made on an invoice along with organization and team information

##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: ai_review_result_group {
    group_label: "Review Details"
    type: string
    sql: case
        when ${ai_reviewed_raw} < '2025-01-22 17:00:00' -- Deprecated logic before ai_category_regulation and ai_server_response were not deprecated
            then case when ${ai_category_regulation_bopt_action} is null then 'Not attempted to review by AI because of lacking category rule'
                 when ${ai_category_regulation_bopt_action} is not null then 'Attempted to be reviewed by AI' end
        when ${ai_reviewed_raw} >= '2025-01-22 17:00:00'
            then case when ${adjustments_ai_verify_adjustment_histories.review_failure_reason} != 'MISSING_ADJUSTMENT_COMPLIANCE_CHECK' then 'Attempted to be reviewed by AI'
                      when ${adjustments_ai_verify_adjustment_histories.review_failure_reason} = 'MISSING_ADJUSTMENT_COMPLIANCE_CHECK' then 'Not attempted to review by AI because of lacking category rule' end
        end;;
    description: "AI review results groupped"
  }

  dimension: ai_review_result_subgroup {
    group_label: "Review Details"
    type: string
    sql: case
        when ${ai_reviewed_raw} < '2025-01-22 17:00:00' -- Deprecated logic before ai_category_regulation and ai_server_response were not deprecated
          then case
            -- Not attempted to review by AI because of lacking category rule
            when ${ai_category_regulation_bopt_action} is null and ${deel_adjustment_category_id} is null and ${adjustment_category_label} != 'Other - Expense' then 'Reason: Simple Category Rule not updated or complex rule not in Deel Engine'
            when ${ai_category_regulation_bopt_action} is null and ${deel_adjustment_category_id} is not null and ${adjustment_category_label} != 'Other - Expense' then 'Reason: Custom category name not reviewed'
            when ${ai_category_regulation_bopt_action} is null and ${deel_adjustment_category_id} is null and ${adjustment_category_label} = 'Other - Expense' then 'Reason: Category Other - Expense selected'

            -- Attempted to be reviewed by AI
            -- Not able to approve by AI
            when ${is_document_validated_by_ai} = false and ${ai_review_result} = 'AWAITING_REVIEW' and ${ai_category_regulation_bopt_action} is not null then 'Reason: Invalid attachment (Not clear invoice or receipt)'
            when ${is_document_validated_by_ai} = true and ${ai_review_result} = 'AWAITING_REVIEW' and ${ai_category_regulation_bopt_action} is not null then 'Reason: Over threshold or document does not meet requirments (missing information)'

            -- Reviewed and correclty processed by AI
            when ${ai_review_result} = 'APPROVED' then 'Expense auto-approved by AI'
            when ${ai_review_result} = 'ESCALATED' then 'Expense escalated to PRM'
            end

        when ${ai_reviewed_raw} >= '2025-01-22 17:00:00'
          then case
          -- Not attempted to review by AI because of lacking category rule
            when ${ai_review_result} != 'APPROVED' and ${adjustments_ai_verify_adjustment_histories.review_failure_reason} = 'MISSING_ADJUSTMENT_COMPLIANCE_CHECK' then 'Not attempted to review by AI'
          -- Not able to approve by AI
            when ${ai_review_result} != 'APPROVED' and ${adjustments_ai_verify_adjustment_histories.review_failure_reason} in ('ADJUSTMENT_NOT_COMPLIANT_SOFT_REVIEW', 'ADJUSTMENT_NOT_COMPLIANT_STRICT_REVIEW', 'ADJUSTMENT_AMOUNT_ABOVE_THRESHOLD') then 'Reason: Over threshold or document does not meet requirments (missing information)'
            when ${ai_review_result} != 'APPROVED' and ${adjustments_ai_verify_adjustment_histories.review_failure_reason} is not null then initcap(replace(${adjustments_ai_verify_adjustment_histories.review_failure_reason}, '_', ' '))

          -- Reviewed and correclty processed by AI
            when ${ai_review_result} = 'APPROVED'  then 'Expense auto-approved by AI'
            when ${ai_review_result} = 'ESCALATED' then 'Expense escalated to PRM'
            end
        else 'Not attempted to review by AI'
        end;;
    description: "AI review results groupped with details"
  }

  dimension: is_compliant {
    group_label: "Review Details"
    type: yesno
    sql: ${is_compliance_check_executed} = true and ${adjustments_compliance_issues.issue} is null ;;
    description: "A compliant adjustment has is_compliance_check_executede and no related issues saved."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_active_organizations {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${dim_contracts.organization_id} ;;
    description: "The distinct number of organizations submitted adjustments."
    drill_fields: [detail*]
  }

  measure: count_adjustments_submitted {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of submitted adjustments."
    drill_fields: [detail*]
  }

  measure: count_adjustments_approved {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of approved, reimbursed and disburse scheduled adjustments."
    filters: [adjustment_status: "APPROVED, REIMBURSED, DISBURSE_SCHEDULED"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_approved {
    group_label: "Percentage Measures"
    type: number
    sql: div0(${count_adjustments_approved}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of approved, reimbursed and disburse scheduled adjustments."
    drill_fields: [detail*]
  }

  measure: total_adjustment_amount_usd {
    group_label: "Sum Measures"
    type: sum
    sql: ${adjustment_amount_usd} ;;
    value_format_name: usd
    description: "The sum of submitted amounts in USD converted on date when adjustment created."
    drill_fields: [detail*]
  }

  measure: avg_adjustment_amount_usd {
    group_label: "Average Measures"
    type: average
    sql: ${adjustment_amount_usd} ;;
    value_format_name: usd
    description: "The average amount of adjustment submitted in USD converted on date when adjustment created."
    drill_fields: [detail*]
  }

  measure: count_adjustments_verified_by_ai {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of verified adjustments by AI"
    filters: [ai_review_result_subgroup: "Expense auto-approved by AI"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_verified_by_ai {
    group_label: "Percentage Measures"
    type: number
    sql: div0(${count_adjustments_verified_by_ai}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of verified adjustments by AI."
    drill_fields: [detail*]
  }

  measure: count_adjustments_verified_by_odp {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of verified adjustments by ODP."
    filters: [on_demand_payroll_id: "NOT NULL"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_verified_by_odp {
    group_label: "Percentage Measures"
    type: number
    sql: div0(${count_adjustments_verified_by_odp}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of verified adjustments by ODP."
    drill_fields: [detail*]
  }

  measure: avg_hours_from_client_review_to_approval_or_now {
    group_label: "Average Measures"
    type: average
    sql: ${hours_from_client_review_to_approval_or_now} ;;
    value_format_name: duration_hours
    description: "AVG Duration in hours from client approved an adjustment to adjustment verified by backoffice team."
  }

  measure: avg_hours_from_client_review_to_bop_verification_or_now {
    group_label: "Average Measures"
    type: average
    sql: ${hours_from_client_review_to_bop_verification_or_now} ;;
    value_format_name: duration_hours
    description: "AVG Duration in hours from client approved an adjustment to adjustment verified by backoffice team."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
