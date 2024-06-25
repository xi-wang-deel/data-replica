include: "/looker/views/dbt_contracts/base/contract_requirements.view.lkml"

view: +contract_requirements {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Hannah Webb' ;;
## Created date:13/06/24;;
## Description:'Refined view for contract requirements';;

#}


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: has_long_description {
    type: yesno
    group_label: "Flags"
    sql: ${long_description} is not null ;;
    description: "Boolean to indicate whether the contract requirement has a long description"
  }

  dimension: has_short_description {
    type: yesno
    group_label: "Flags"
    sql: ${short_description} is not null ;;
    description: "Boolean to indicate whether the contract requirement has a description"
  }

  dimension: has_any_description {
    type: yesno
    group_label: "Flags"
    sql: ${has_long_description} or ${has_short_description} ;;
    description: "Boolean to indicate whether the contract requirement has any description"
  }

  dimension: length_of_short_description {
    group_label: "Descriptions"
    type: number
    sql: len(${short_description}) ;;
    description: "Character length of the short description"
  }

  dimension: length_of_long_description {
    group_label: "Descriptions"
    type: number
    sql: len(${long_description}) ;;
    description: "Character length of the long description"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_requirements_with_fillable_forms {
    type: count_distinct
    group_label: "Count Requirements"
    sql: ${contract_requirement_id} ;;
    filters: [is_deel_fillable: "yes"]
    drill_fields: [detail*]
    description: "Number of unique contract requirements that have Deel fillable forms, regardless of product type or country."
  }

  measure: count_requirements {
    type: count_distinct
    group_label: "Count Requirements"
    sql: ${contract_requirement_id} ;;
    drill_fields: [detail*]
    description: "Number of unique contract requirements."
  }

  measure: count_unique_titles_with_fillable_forms {
    type: count_distinct
    sql: ${title} ;;
    filters: [is_deel_fillable: "yes"]
    drill_fields: [detail*]
    description: "Number of unique requirement titles that have Deel fillable forms, regardless of product type or country."
  }

  measure: count_requirements_with_descriptions {
    type: count_distinct
    group_label: "Count Requirements"
    sql: ${contract_requirement_id} ;;
    filters: [has_any_description: "yes"]
    drill_fields: [detail*]
    description: "Number of unique contract requirements that have a description, regardless of product type or country."
  }

  measure: count_requirements_with_short_descriptions {
    type: count_distinct
    group_label: "Count Requirements"
    sql: ${contract_requirement_id} ;;
    filters: [has_short_description: "yes"]
    drill_fields: [detail*]
    description: "Number of unique contract requirements that have a short description, regardless of product type or country."
  }

  measure: count_requirements_with_long_descriptions {
    type: count_distinct
    group_label: "Count Requirements"
    sql: ${contract_requirement_id} ;;
    filters: [has_long_description: "yes"]
    drill_fields: [detail*]
    description: "Number of unique contract requirements that have a long description, regardless of product type or country."
  }

  measure: pct_requirements_with_fillable_forms {
    type: number
    label: "% of requirements with fillable forms"
    group_label: "Percentage of Requirements"
    sql: ${count_requirements_with_fillable_forms} / nullif(${count_requirements},0) ;;
    drill_fields: [detail*]
    description: "Percentage of requirements that have Deel fillable forms"
    value_format_name: percent_2
  }

  measure: pct_requirements_with_short_descriptions {
    type: number
    label: "% of requirements with short descriptions"
    group_label: "Percentage of Requirements"
    sql: ${count_requirements_with_short_descriptions} / nullif(${count_requirements},0) ;;
    drill_fields: [detail*]
    description: "Percentage of requirements that have short descriptions"
    value_format_name: percent_2
  }

  measure: pct_requirements_with_long_descriptions {
    type: number
    label: "% of requirements with long descriptions"
    group_label: "Percentage of Requirements"
    sql: ${count_requirements_with_long_descriptions} / nullif(${count_requirements},0) ;;
    drill_fields: [detail*]
    description: "Percentage of requirements that have long descriptions"
    value_format_name: percent_2
  }

  measure: pct_requirements_with_any_descriptions {
    type: number
    label: "% of requirements with any description"
    group_label: "Percentage of Requirements"
    sql: ${count_requirements_with_descriptions} / nullif(${count_requirements},0) ;;
    drill_fields: [detail*]
    description: "Percentage of requirements that have any description"
    value_format_name: percent_2
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
