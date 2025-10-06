view: netsuite_reconciliation_events_overview {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.netsuite_reconciliation_events_overview
   -- if prod -- analytics.accounting.netsuite_reconciliation_events_overview
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:06/05/25;;
## Updated date:06/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key taking on date, accounting event and platform amount_usd"
  }

  dimension: date {
    type: date
    sql: ${TABLE}.date ;;
    description: "Spine of model, allows day-over-day comparison"
  }

  dimension: saved_at {
    type: date
    sql: ${TABLE}.saved_at ;;
    description: "Date at which the record was saved"
  }

  dimension: accounting_event {
    type: string
    sql: ${TABLE}.accounting_event ;;
    description: "Accounting reconciliation events:
                    revenue_parent_invoices
                    accounts_recievable
                    contractor_balances
                    prepaid_billing_liability
                    contractor_payins
                    contractor_clearing
                    deposits
                    revenue_contractor_withdrawals
                    contractor_withdrawals
                    contractor_withdrawal_clearing"
  }

  dimension: platform_amount_usd {
    type: number
    sql: ${TABLE}.platform_amount_usd ;;
    description: "Platform value of event up until that given date in USD"
  }

  dimension: netsuite_amount_usd {
    type: number
    sql: ${TABLE}.netsuite_amount_usd ;;
    description: "Netsuite balance amount as of this date"
  }

#}

}
