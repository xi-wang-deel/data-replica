view: fact_gp_reruns {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_gp_reruns
   -- if prod -- analytics.payroll.fact_gp_reruns
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/13/2025;;
## Updated date:02/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Concatenation of payroll event ID and payroll event version"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Identification of payroll cycle with a payroll change (rerun)"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "The entity ID of the payroll cycle with rerun"
  }

  dimension: invoice_oid {
    type: string
    sql: ${TABLE}.invoice_oid ;;
    description: "Invoice OID that the rerun was charged         "
  }

  dimension: cycle_change_reason {
    type: string
    sql: ${TABLE}.cycle_change_reason ;;
    description: "The reason for change (rerun) in the cycle"
  }

  dimension: payroll_event_version {
    type: string
    sql: ${TABLE}.payroll_event_version ;;
    description: "The version of payroll cycle the change reason (rerun) is requested"
  }

  dimension: global_rerun_fee_flat {
    type: number
    sql: ${TABLE}.global_rerun_fee_flat ;;
    description: "The fee for global rerun"
  }

  dimension: is_change_charged {
    type: yesno
    sql: ${TABLE}.is_change_charged ;;
    description: "TRUE if the change reason (rerun) should be charged.
    Deel drive changes are not charged while changes requested by the client are.
    If the reason is 'other', the PRM decide whether to charge or not         "
  }

  dimension: rerun_driver  {
    type: string
    sql:  case
          when is_change_charged = TRUE then 'Client Driven'
          when is_change_charged = FALSE then 'Deel Driven'
          end;;
    description: "The driver of the rerun. E.g, Deel Driven vs Client Driven"
  }

  dimension: cycle_change_reason_original {
    type: string
    sql: ${TABLE}.cycle_change_reason_original ;;
    description: "The original unparsed reason for change (rerun) in the cycle"
  }

  dimension: change_reason_detail {
    type: string
    sql: ${TABLE}.change_reason_detail ;;
    description: "The details of why the cycle has been reran"
  }

  measure: count_rerun {
    type: count_distinct
    sql:  ${unique_key} ;;
    description: "count the numbers of distinct rerun"
    drill_fields: [payroll_event_id, dim_gp_entities.legal_entity_name, payroll_legal_entity_id, payroll_event_version, cycle_change_reason, change_reason_detail, rerun_driver, is_change_charged, global_rerun_fee_flat]
  }



#}

}
