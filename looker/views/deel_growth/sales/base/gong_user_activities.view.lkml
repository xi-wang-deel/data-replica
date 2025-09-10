view: gong_user_activities {
  sql_table_name:
   -- if dev -- dev_analytics.sales.gong_user_activities
   -- if prod -- analytics.sales.gong_user_activities
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'SALES' ;;
## Created date:10/09/25;;
## Updated date:10/09/25;;
## Description:'All activities from a user on a conversation from Gong';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    hidden:  yes
    description: ""
  }

  dimension: conversation_key {
    type: string
    sql: ${TABLE}.conversation_key ;;
    hidden:  yes
    description: "The Gong key that is present in the majority of the tables and can be used to join the data together."
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
    description: "Full name of the user who performed the activity on the conversation."
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "Email address of the user who performed the activity on the conversation."
  }

  dimension: activity_type {
    type: string
    sql: ${TABLE}.activity_type ;;
    description: "The type of activity of the user: gave comment, received comment, gave feedback, among others."
  }

  dimension_group: activity_ {
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    type: time
    sql: ${TABLE}.activity_date ;;
    description: "The date of the activity."
  }
}
