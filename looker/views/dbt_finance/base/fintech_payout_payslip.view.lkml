view: fintech_payout_payslip {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_finance.fintech_payout_payslip
   -- if prod -- analytics.dbt_finance.fintech_payout_payslip
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:05/07/24;;
## Updated date:05/07/24;;
## Description:'Capturing the financial transaction for payslips payouts';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payout_payslip_id {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.payout_payslip_id ;;
    description: "Surrogate key generated from contract_id and invoice_id"
  }

  dimension: payslip_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payslip_id ;;
    description: "PK showing the unique id of each row"
  }

  dimension: contract_oid {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Contract OID. FK for multiples tables"
  }

  dimension: g2n_report_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.g2n_report_id ;;
    description: "Reference to G2NReport parent"
  }

  dimension: g2n_report_item_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.g2n_report_item_id ;;
    description: ""
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "Unique identifier of each TMS Reconciliation"
  }

  dimension: financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_transaction_id ;;
    description: "PK"
  }

  dimension: financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: payslip_type {
    type: string
    sql: ${TABLE}.payslip_type ;;
    description: "The payslip contract type. Could be EOR, GP, PEO or HRIS"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Shows the transaction currency"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "Describes if the balance was created by system or manually"
  }

  dimension: direction {
    type: string
    sql: ${TABLE}.direction ;;
    description: "Describes the transaction movement (payin or payout):
            1.INCOMING
            2.OUTGOING"
  }

  dimension: payslip_tms_type {
    type: string
    sql: ${TABLE}.payslip_tms_type ;;
    description: "Indicates the data quality join between platform (payslip) and tms"
  }

  dimension: base_salary {
    type: string
    sql: ${TABLE}.base_salary ;;
    description: "Payslip base salary"
  }

  dimension: net_pay {
    type: string
    sql: ${TABLE}.net_pay ;;
    description: "Payslip netpay"
  }

  dimension: amount {
    type: string
    sql: ${TABLE}.amount ;;
    description: "Shows the transaction amount"
  }

  dimension: fee {
    type: string
    sql: ${TABLE}.fee ;;
    description: "Shows the transaction fee"
  }

  dimension: is_reconciled {
    type: yesno
    sql: ${TABLE}.is_reconciled ;;
    description: "boolean flag demonstrated"
  }

  dimension: usd_amount {
    type: string
    sql: ${TABLE}.usd_amount ;;
    description: "Shows the transaction amount in USD"
  }

  dimension: is_duplicate_payslip {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_duplicate_payslip ;;
    description: "Bool that indicates if payslip_id is duplicate in model"
  }

  dimension_group: payslip_created_at {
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
    sql: ${TABLE}.payslip_created_at ;;
    description: "Payslip creation timestamp"
  }

  dimension_group: tms_created_at {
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
    sql: ${TABLE}.tms_created_at ;;
    description: "TMS creation timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{

#}

}
