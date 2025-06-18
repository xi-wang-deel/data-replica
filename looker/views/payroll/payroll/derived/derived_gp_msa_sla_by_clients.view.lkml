view: derived_gp_msa_sla_by_clients {
derived_table: {
  sql:
    with jira as (
            select
              i.*,
              s.sla_name,
              s.is_sla_breached
            from
              analytics.jira.fact_jira_issues i
              left join analytics.jira.fact_jira_slas s on i.issue_id = s.issue_id
            where
              i.issue_type in (
                'Competitor Escalations', 'Global Client Escalations',
                'Client Escalation'
              )
          ),
          quality as (
            select
            distinct
              ql.contract_oid,
              ql.payroll_event_id,
              pc.payroll_legal_entity_id,
              pc.payroll_legal_entity_country_code,
              ql.cycle_start_date,
              ql.cycle_end_date,
              ql.was_payroll_submission_late,
              ql.payment_request_status,
              ql.rerun_driver,
              pc.funding_payment_completed_at,
              pc.expected_payroll_funding_date,
              pc.funding_status,
              pri.total_usd,
              pri.count_cycles_in_invoice,
              coalesce(
                pc.funding_payment_completed_at > pc.expected_payroll_funding_date,
                false
              ) as was_funding_late,
              case when ql.payment_request_status = 'late'
              and coalesce(
                pc.funding_payment_completed_at > pc.expected_payroll_funding_date,
                false
              ) = false
              and ql.was_payroll_submission_late = false
              and (
                ql.rerun_driver not in ('Client Driven', 'Both')
                or ql.rerun_driver is null
              ) then true else false end as is_late_payment_post_justifed,
              case when ql.has_net_pay_variance_post_approval = true
              and (
                ql.rerun_driver not in ('Client Driven', 'Both')
                or ql.rerun_driver is null
              ) then true else false end as is_payslip_inaccurate,
              en.organization_id,
              case when j.is_sla_breached = true then true else false end as is_ticket_sla_breached
            from
              analytics.rpt_payroll.rpt_payroll_quality_by_contract ql
              left join analytics.payroll.fact_payroll_cycles pc on ql.payroll_event_id = pc.payroll_event_id
              left join analytics.payroll.dim_gp_entities en on ql.payroll_legal_entity_id = en.payroll_legal_entity_id
              left join jira j on en.organization_id = j.opsf_org_id
              and j.created_at between ql.cycle_start_date
              and ql.cycle_end_date
              left join analytics.rpt_payroll.rpt_payroll_pricing_and_billing_by_contract pri
              on ql.payroll_event_id = pri.payroll_event_id
            where
              ql.experience_type = 'GP'
              and ql.cycle_start_date between '2024-01-01'
              and current_date()
          )
          select
            *,
            case when is_late_payment_post_justifed = true
              or is_payslip_inaccurate = true
              or is_ticket_sla_breached = true
              then true
              else false
              end
              as is_client_msa_sla_breached
          from
            quality;;
}

dimension: contract_oid {
  type: string
  sql: ${TABLE}."CONTRACT_OID" ;;
}

dimension: payroll_event_id {
  type: string
  sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
}

dimension_group: cycle_start {
  type: time
  datatype: datetime
  timeframes: [
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}."CYCLE_START_DATE" ;;
}

dimension_group: cycle_end {
  type: time
  datatype: datetime
  timeframes: [
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}."CYCLE_END_DATE" ;;
}

dimension: was_payroll_submission_late {
    type: yesno
    sql: ${TABLE}."WAS_PAYROLL_SUBMISSION_LATE" ;;
}

dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
}

dimension: payroll_legal_entity_country_code {
  type: string
  sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_COUNTRY_CODE" ;;
}

dimension: payment_request_status {
  type: string
  sql: ${TABLE}."PAYMENT_REQUEST_STATUS" ;;
}

dimension: rerun_driver {
  type: string
  sql: ${TABLE}."RERUN_DRIVER" ;;
}

dimension_group: funding_payment_completed_at {
  type: time
  sql: ${TABLE}."FUNDING_PAYMENT_COMPLETED_AT" ;;
}

dimension_group: expected_payroll_funding_date {
  type: time
  sql: ${TABLE}."EXPECTED_PAYROLL_FUNDING_DATE" ;;
}

dimension: funding_status {
  type: string
  sql: ${TABLE}."FUNDING_STATUS" ;;
}

dimension: was_funding_late {
  type: yesno
  sql: ${TABLE}."WAS_FUNDING_LATE" ;;
}

dimension: is_late_payment_post_justifed {
  type: yesno
  sql: ${TABLE}."IS_LATE_PAYMENT_POST_JUSTIFED" ;;
}

dimension: is_payslip_inaccurate {
  type: yesno
  sql: ${TABLE}."IS_PAYSLIP_INACCURATE" ;;
}

dimension: organization_id {
  type: number
  sql: ${TABLE}."ORGANIZATION_ID" ;;
}

dimension: is_ticket_sla_breached {
  type: yesno
  sql: ${TABLE}."IS_TICKET_SLA_BREACHED" ;;
}

dimension: is_client_msa_sla_breached {
  type: yesno
  sql: ${TABLE}."IS_CLIENT_MSA_SLA_BREACHED" ;;
}

dimension: total_usd{
  type: number
  sql: ${TABLE}.total_usd ;;
  value_format: "$0.00"
  description: "The total amount of the invoice's line item in USD"
}

dimension: count_cycles_in_invoice {
  type: number
  sql: ${TABLE}.count_cycles_in_invoice ;;
  description: "The number of cycles that each invoice is charging"
}

dimension: amount_per_cycle {
  type: number
  sql: ${total_usd}/${count_cycles_in_invoice} ;;
  description: "The total amount of the invoice's line item in USD divided by the number of cycles in the invoice"
  value_format: "$###,###"
}

#}

##################
#----MEASURES----#
##################

#{

measure: count_total_clients {
  type: count_distinct
  sql: ${organization_id} ;;
  description: "count distinct total clients"
}

measure: count_clients_msa_slas_breached {
  type: count_distinct
  sql: ${organization_id} ;;
  description: "count distinct clients with breached slas"
  filters: [is_client_msa_sla_breached: "yes"]
  drill_fields: [detail*]
}

  measure: count_clients_with_late_payment {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count distinct clients with late payment post justified reasons"
    filters: [is_late_payment_post_justifed: "yes"]
    drill_fields: [detail*]
  }

  measure: count_clients_with_inaccurate_payslip {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count distinct clients with inaccurate payslips - meaning the client has their contracts with net pay variances created after the package has been approved"
    filters: [is_payslip_inaccurate: "yes"]
    drill_fields: [detail*]
  }

  measure: count_clients_with_late_incident_response {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count distinct clients with late inident response - the escalated Jira ticket has breached SLAs"
    filters: [is_ticket_sla_breached: "yes"]
    drill_fields: [detail*]
  }

  measure: total_fee_of_breached_clients {
    type: sum_distinct
    sql_distinct_key: ${payroll_event_id} ;;
    sql: ${amount_per_cycle} ;;
    filters: [is_client_msa_sla_breached: "yes"]
    value_format: "$#,##0.00"
  }

  measure: total_fee_of_breached_clients_2pct {
    type: number
    sql: ${total_fee_of_breached_clients} * 0.02 ;;
    value_format_name: usd
  }

  measure: total_fee_of_breached_clients_5pct {
    type: number
    sql: ${total_fee_of_breached_clients} * 0.05 ;;
    value_format_name: usd
  }


set: detail {
  fields: [
    organization_id,
    payroll_legal_entity_country_code,
    payroll_legal_entity_id,
    payroll_event_id,
    cycle_start_date,
    cycle_end_date,
    was_payroll_submission_late,
    was_funding_late,
    payment_request_status,
    rerun_driver,
    is_late_payment_post_justifed,
    is_payslip_inaccurate,
    is_ticket_sla_breached,
    is_client_msa_sla_breached
  ]
}
}
