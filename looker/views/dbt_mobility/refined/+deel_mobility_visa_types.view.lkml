include: "/looker/views/dbt_mobility/base/deel_mobility_visa_types.view.lkml"
view: +deel_mobility_visa_types {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [id,
             requirement_id,
             country,
             region,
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

  }
