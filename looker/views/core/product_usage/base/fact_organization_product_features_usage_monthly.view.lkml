view: fact_organization_product_features_usage_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_organization_product_features_usage_monthly
   -- if prod -- analytics.core.fact_organization_product_features_usage_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:06/10/24;;
## Updated date:06/10/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    hidden: yes
    description: "This is a unique md5 hash on date, organization_id, feature_name, and metric_name."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}.reporting_month ;;
    description: "Reporting month. When a month is completed - it displays last day of a month. If a month is current month - it displays most recent date from the PDH model."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key to organization table"
  }

  dimension: feature_category {
    type: string
    sql: ${TABLE}.feature_category ;;
    description: "This is the category of features, for example EOR which will contain all features related to the EOR Product."
  }

  dimension: feature_name {
    type: string
    sql: ${TABLE}.feature_name ;;
    description: "This is the official name for each feature."
  }

  dimension: input_metric_1_name {
    type: string
    group_label: "Input metric dimensions"
    sql: ${TABLE}.input_metric_1_name ;;
    description: "Name of the first input metric. This is the name of the numerator."
  }

  dimension: input_metric_2_name {
    type: string
    group_label: "Input metric dimensions"
    sql: ${TABLE}.input_metric_2_name ;;
    description: "Name of the second input metric. This is the name of the denominator."
  }

  dimension: output_metric_name {
    type: string
    group_label: "Output metric dimensions"
    sql: ${TABLE}.output_metric_name ;;
    description: "In most cases, this the name of the output metric which is input 1 divided by input 2. It is typically represented as a percent."
  }

  dimension: input_metric_1 {
    type: number
    group_label: "Input metric dimensions"
    sql: ${TABLE}.input_metric_1 ;;
    description: "Numerator metric value."
  }

  dimension: input_metric_2 {
    type: number
    group_label: "Input metric dimensions"
    sql: ${TABLE}.input_metric_2 ;;
    description: "Denominator metric value."
  }

  dimension: output_metric {
    type: number
    group_label: "Output metric dimensions"
    sql: ${TABLE}.output_metric ;;
    description: "This is input 1 divided by input 2, represented as a percent."
  }

  dimension: adoption_status {
    type: string
    sql: ${TABLE}.adoption_status ;;
    description: "Case when statement that depending on usage emits three values: early_adoption, adopted, no_adoption."
  }

  dimension: is_adopted {
    type: yesno
    sql: ${TABLE}.is_adopted ;;
    description: "Boolean that indicates whether the feature is adopted by a specific organization on a specific date."
  }

}
