include: "/looker/views/dbt_mobility/base/deel_mobility_visa_types.view.lkml"
view: +deel_mobility_visa_types {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [id,
             requirement_id,
             country_code,
             deel_region,
             name]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: was_country_manager_created {
    type: yesno
    sql: case when ${requirement_id} is not null then true else false end;;
    description: "Was the visa type created using the country manager product"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: total_country_manager_created_types {
    type: count_distinct
    sql: ${requirement_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of visa types created using the country manager product"
  }

  measure: total_visa_types {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of visa types created using the country manager product"
  }

  measure: total_eor_support_countries {
    type: count_distinct
    sql: case when ${country_has_eor_support} then ${country_code} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of countries for which we have EOR support"
  }

  measure: total_standalone_support_countries {
    type: count_distinct
    sql: case when ${country_has_standalone_support} then ${country_code} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of countries for which we have EOR support"
  }

  measure: total_eor_support_visas {
    type: count_distinct
    sql: case when contains(${support_type}, 'EOR') then ${id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of visas for which we have EOR support"
  }

  measure: total_standalone_support_visas {
    type: count_distinct
    sql: case when contains(${support_type}, 'STANDALONE') then ${id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of visas for which we have Standalone support"
  }

  }
