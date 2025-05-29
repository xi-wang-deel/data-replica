view: dim_optimizely_experiments {
  sql_table_name:
   -- if dev -- dev_analytics.growth.dim_optimizely_experiments
   -- if prod -- analytics.growth.dim_optimizely_experiments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:05/22/25;;
## Updated date:05/22/25;;
## Description:'This tables contains the variant for each profile under an Optimizely A/B test.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
  }

  dimension: optimizely_experiment_id {
    type: string
    label: "Experiment ID"
    group_label: "IDs"
    sql: ${TABLE}.optimizely_experiment_id ;;
    description: "ID of the Optimizely experiment."
  }

  dimension: optimizely_variation_id {
    type: string
    label: "Variation ID"
    group_label: "IDs"
    sql: ${TABLE}.optimizely_variation_id ;;
    description: "ID of the Optimizely variation shown within the experiment."
  }

  dimension: profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.profile_id ;;
    description: "This is the legacy integer profile_id which connects to the BE tables"
  }

  dimension: profile_category {
    type: number
    sql: ${TABLE}.profile_category ;;
    description: "This is the legacy integer profile_id which connects to the BE tables"
  }

  dimension: profile_uuid {
    type: string
    hidden: yes
    sql: ${TABLE}.profile_uuid ;;
    description: "UUID of the profile."
  }

  dimension: optimizely_experiment_name {
    type: string
    label: "Experiment name"
    sql: ${TABLE}.optimizely_experiment_name ;;
    description: "Name of the Optimizely experiment."
  }

  dimension: optimizely_variation_name {
    type: string
    label: "Variation name"
    sql: ${TABLE}.optimizely_variation_name ;;
    description: "Name of the Optimizely variation shown within the experiment."
  }

  dimension_group: experiment_entry_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.experiment_entry_at ;;
    description: "Timestamp of the user's first entry into the experiment variation."
  }

#}

}
