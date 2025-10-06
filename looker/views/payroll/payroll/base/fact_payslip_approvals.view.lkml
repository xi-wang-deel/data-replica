view: fact_payslip_approvals {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_payslip_approvals
    -- if prod -- analytics.payroll.fact_payslip_approvals
    ;;

  dimension: approver_user_id {
    type: number
    description: "Approver user ID of payslips "
    sql: ${TABLE}."APPROVER_USER_ID" ;;
  }

  dimension_group: created {
    type: time
    description: "Timestamp when the user approved the payslip"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: payslip_id {
    type: number
    description: "Ref to public.payslip data source"
    sql: ${TABLE}."PAYSLIP_ID" ;;
  }

  dimension: payslip_approver_user_id {
    type: number
    sql: concat(${TABLE}."PAYSLIP_ID", '-', ${TABLE}."APPROVER_USER_ID") ;;
    primary_key: yes
    hidden: yes
  }

  measure: count {
    type: count
    drill_fields: []
  }

# There can only be 1 AI approval per payslip
  measure: count_ai_approvals {
    type: sum
    sql: case when ${approver_user_id} = -123 then 1 else 0 end ;;
    drill_fields: []
  }

# 2nd approval only happens after -123 approval
  measure: count_ai_full_approvals {
    type: sum
    sql: case when ${approver_user_id} = -54321 then 1 else 0 end ;;
    drill_fields: []
  }

  measure: count_manual_approvals {
    type: sum
    sql: case when ${approver_user_id} > 0 then 1 else 0 end ;;
    drill_fields: []
  }

  measure: count_manual_approved_payslips {
    type: count_distinct
    description: "This metric tracks the number of payslips that were manually approved, defining by they were not approved by AI"
    sql: case when ${approver_user_id} > 0 then ${payslip_id} end ;;
    drill_fields: []
  }
}
