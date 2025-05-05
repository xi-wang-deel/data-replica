view: mobile_app_metrics_daily {
  sql_table_name:
   -- if dev -- dev_analytics.mobile_app.mobile_app_metrics_daily
   -- if prod -- analytics.mobile_app.mobile_app_metrics_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/03/24;;
## Updated date:09/03/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique Id for the record"
    primary_key: yes
  }

  dimension_group: report {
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
    sql: ${TABLE}.date ;;
    description: "Date of the report"
  }

  dimension: store {
    type: string
    sql: ${TABLE}.store ;;
    description: "What store the actions were done in"
  }

  dimension: number_logins {
    type: number
    sql: ${TABLE}.number_logins ;;
    description: "sum of all the logins from the mobile app"
  }

  dimension: number_mobile_2fa_logins {
    type: number
    sql: ${TABLE}.number_mobile_2fa_logins ;;
    description: "sum of all the logins through MFA"
  }

  dimension: number_mobile_qr_logins {
    type: number
    sql: ${TABLE}.number_mobile_qr_logins ;;
    description: "sum of all the logins through QR scan code"
  }

  dimension: number_reviews {
    type: number
    sql: ${TABLE}.number_reviews ;;
    description: "number of reviews in both stores"
  }

  dimension: total_rating {
    type: number
    sql: ${TABLE}.total_rating ;;
    description: "sum of all the ratings from the stores"
  }

  dimension: number_downloads {
    type: number
    sql: ${TABLE}.number_downloads ;;
    description: "sum of all the downloads from the stores"
  }

  dimension: number_uninstalls {
    type: number
    sql: ${TABLE}.number_uninstalls ;;
    description: "sum of all uninstalls from the stores"
  }

  dimension: number_crashes {
    type: number
    sql: ${TABLE}.number_crashes ;;
    description: "sum of all the crashes from the stores"
  }

#}

}
