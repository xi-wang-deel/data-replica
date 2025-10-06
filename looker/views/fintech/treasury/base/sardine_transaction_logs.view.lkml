view: sardine_transaction_logs {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.sardine_transaction_logs
   -- if prod -- analytics.treasury.sardine_transaction_logs
   ;;
##################
#---VIEW ADMIN---#
##################
#{
## Owner:'CARLOS_LOPEZ' ;;
## Created date:01/14/25;;
## Updated date:01/14/25;;
## Description:'';;
#}
##################
#---DIMENSIONS---#
##################
#{
    dimension: sardine_transaction_id {
      type: string
      primary_key:  yes
      sql: ${TABLE}.sardine_transaction_id ;;
      description: "Id of the sardine transaction, model's unique key"
    }
    dimension: transaction_id {
      type: string
      sql: ${TABLE}.transaction_id ;;
      description: "Transaction id of the sardine transaction"
    }
    dimension: session_key {
      type: string
      sql: ${TABLE}.session_key ;;
      description: "Session Key of the sardine transaction"
    }
    dimension: task_name {
      type: string
      sql: ${TABLE}.task_name ;;
      description: "Name of the task logging the transaction"
    }
    dimension_group: updated_at {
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
      description: "The timestamp when the row was updated."
    }
    dimension_group: _fivetran_synced {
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
      sql: ${TABLE}._fivetran_synced ;;
      description: "The UTC timestamp when Fivetran last successfully synced the row."
    }
    dimension_group: created_at {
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
      description: "The timestamp when the row was created."
    }
    dimension: payload {
      type: string
      sql: ${TABLE}.payload ;;
      description: "Sardine Transaction payload"
    }
#}

}
