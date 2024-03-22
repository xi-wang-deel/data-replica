view: fact_payment_rfis {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.fact_payment_rfis
        -- if prod -- analytics.dbt_payments.fact_payment_rfis
    ;;

  dimension: deel_invoice_id {
    type: string
    sql: ${TABLE}."DEEL_INVOICE_ID" ;;
  }

  dimension: deel_responed {
    type: string
    sql: ${TABLE}."DEEL_RESPONED" ;;
  }

  dimension: deel_withdrawal_id {
    type: string
    sql: ${TABLE}."DEEL_WITHDRAWAL_ID" ;;
  }

  dimension: link {
    type: string
    sql: ${TABLE}."LINK" ;;
  }

  dimension: psp {
    type: string
    sql: ${TABLE}."PSP" ;;
  }

  dimension: psp_last_status {
    type: string
    sql: ${TABLE}."PSP_LAST_STATUS" ;;
  }

  dimension: rfi_created_at {
    type: string
    sql: ${TABLE}."RFI_CREATED_AT" ;;
  }

  dimension: rfi_id {
    type: number
    sql: ${TABLE}."RFI_ID" ;;
  }

  dimension: rfi_subject {
    type: string
    sql: ${TABLE}."RFI_SUBJECT" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}

view: payment_rfis_kpi {

  derived_table: {
    sql:
        select
          a.month,
          b.total_rfis,
          a.total_payments
        from (
          select
            date_trunc('month', "CREATED_AT") as month,
            count(*) as total_payments
          from "DBT_PAYMENTS"."FACT_PAYMENTS"
          where "IS_ERROR" = 0
          group by 1
        ) a
        left join (
          select
            date_trunc('month', "RFI_CREATED_AT"::date) as month,
            count(*) as total_rfis
          from "DBT_OKRS"."FACT_PAYMENT_RFIS"
          where "TYPE" = 'RFI'
          group by 1
        ) b on a.month = b.month
        order by 1 desc
        ;;
  }

  measure: count {
    type: count
  }

  dimension_group: month {
    type: time
    sql: ${TABLE}.month ;;
  }

  measure: total_rfis {
    type: sum
    sql: ${TABLE}.total_rfis ;;
  }

  measure: total_payments {
    type: sum
    sql: ${TABLE}.total_payments ;;
  }



}
