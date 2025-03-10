view: fact_api_ingestions {
  sql_table_name: 
   -- if dev -- dev_analytics.data_internal.fact_api_ingestions
   -- if prod -- analytics.data_internal.fact_api_ingestions
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARTIN_WANJIRU' ;;
## Created date:03/10/25;;
## Updated date:03/10/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "A surrogate unique key for each API ingestion"
    primary_key: yes
  }

  dimension: dag_id {
    type: string
    sql: ${TABLE}.dag_id ;;
    description: "ID for the DAG that ran the job to ingest data from the API"
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.task_id ;;
    description: "ID for the airflow task ran the job to ingest data from the API"
  }

  dimension: url {
    type: string
    sql: ${TABLE}.url ;;
    description: "The API endpoint full url"
  }

  dimension: endpoint {
    type: string
    sql: ${TABLE}.endpoint ;;
    description: ""
  }

  dimension: payload {
    type: string
    sql: ${TABLE}.payload ;;
    description: "payload data for the request"
  }

  dimension: parameters {
    type: string
    sql: ${TABLE}.parameters ;;
    description: "Request parameters"
  }

  dimension: request_method {
    type: string
    sql: ${TABLE}.request_method ;;
    description: "Request method"
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}.error_message ;;
    description: "Response error message"
  }

  dimension: operator {
    type: string
    sql: ${TABLE}.operator ;;
    description: "The hook used to set up the API ingestion"
  }

  dimension: status_code {
    type: number
    sql: ${TABLE}.status_code ;;
    description: "Response status code"
  }

  dimension: rows_retrieved {
    type: number
    sql: ${TABLE}.rows_retrieved ;;
    description: "Number of rows retried by the ingestion"
  }

  dimension: request_duration {
    type: number
    sql: ${TABLE}.request_duration ;;
    description: ""
  }

  dimension: success {
    type: yesno
    sql: ${TABLE}.success ;;
    description: "True if the API call was successful, false if otherwise"
  }

  dimension: created_date {
    type: date
    sql: ${TABLE}.created_date ;;
    description: "Date of the API call"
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
    description: "Timestamp for the API ingestion"
  }

#}

}