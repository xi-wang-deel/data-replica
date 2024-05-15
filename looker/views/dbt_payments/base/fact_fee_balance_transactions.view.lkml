view: fact_fee_balance_transactions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.fact_fee_balance_transactions
    -- if prod -- analytics.dbt_payments.fact_fee_balance_transactions
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Bohdan Karasov' ;;
## Created date: 04/19/24 ;;
## Updated date: 04/19/24  ;;
## Description: 'This view was designed to store client Deel billing credit transactions' ;;

#}

##################
#------SETS------#
##################

#{

    set: detail {
      fields: [ organization_id, fee_balance_transaction_id, invoice_id , type, created_date, canceled_date, amount
      ]
    }

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: fee_balance_transaction_id{
      type: number
      primary_key: yes
      sql: ${TABLE}.fee_balance_transaction_id ;;
      description: "Primary key"
    }

    dimension: organization_id {
      type: number
      sql: ${TABLE}.organization_id ;;
      description: "Reference to Organizations table"
    }

    dimension: invoice_id {
      type: number
      sql: ${TABLE}.invoice_id ;;
      description: "ID of the invoice which the transaction belongs to"
    }

    dimension: type {
      type: string
      sql: ${TABLE}.type ;;
      description: "Transaction types"
    }

    dimension: amount {
      type: number
      sql: ${TABLE}.amount ;;
      description: "Amount on the transaction"
    }

    dimension_group: created {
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
      description: "The timestamp of when the transaction was created"
    }

    dimension_group: updated {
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
      description: "The timestamp of when a transaction is updated"
    }

    dimension_group: canceled {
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
      sql: ${TABLE}.canceled_at ;;
      description: "The timestamp of when a transaction is cancelled"
    }

#}

##################
#----MEASURES----#
##################

#{

    measure: count {
      hidden: no
      type: count
      drill_fields: [detail*]
    }


#}

  }
