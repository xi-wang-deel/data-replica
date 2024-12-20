view: fact_deel_engine_rule_categories {
  label: "fact_deel_engine_rule_categories"
  sql_table_name:
   -- if dev -- sand_joaod_analytics.deel_engine.fact_deel_engine_rule_categories
   -- if prod -- analytics.deel_engine.fact_deel_engine_rule_categories
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 12/20/24;;
## Updated date: 12/20/24;;
## Description: 'View model with dimensions for each rule's category. One rule can have one or more category with multiple dimensions';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: rule_category_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.rule_category_id ;;
    description: "ID of the rule output related to categories"
  }

  dimension: rule_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rule_id ;;
    description: "Reference to the rule"
  }

  dimension: category_name {
    type: string
    group_label: "Category Information"
    sql: ${TABLE}.category_name ;;
    description: "Name of category"
  }

  dimension: bopt_action {
    type: string
    group_label: "Category Information"
    sql: ${TABLE}.bopt_action ;;
    description: "Value of category's BOPT"
  }

  dimension: is_document_required {
    type: yesno
    group_label: "Category Information"
    sql: ${TABLE}.is_document_required ;;
    description: "TRUE if the category's document is required. In admin, the values are Yes and No instead of TRUE and FALSE"
  }

  dimension_group: category_created_at {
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
    sql: ${TABLE}.category_created_at ;;
    description: "Date when the category was created"
  }

  dimension_group: category_updated_at {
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
    sql: ${TABLE}.category_updated_at ;;
    description: "Last date when the category was updated"
  }

  dimension_group: bopt_created_at {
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
    sql: ${TABLE}.bopt_created_at ;;
    description: "Date when the BOPT value was created"
  }

  dimension_group: bopt_updated_at {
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
    sql: ${TABLE}.bopt_updated_at ;;
    description: "Last date when the BOPT value was updated"
  }

  dimension_group: is_doc_required_created_at {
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
    sql: ${TABLE}.is_doc_required_created_at ;;
    description: "Date when the document requirement was created"
  }

  dimension_group: is_doc_required_updated_at {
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
    sql: ${TABLE}.is_doc_required_updated_at ;;
    description: "Last date when the document requirement was updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    label: "Count Categories"
    description: "Count of all rule's categories"
  }

  measure: count_rules {
    type: count_distinct
    sql: ${rule_id} ;;
    label: "Count Rules"
    description: "Count of all distinct rule"
  }


#}

}
