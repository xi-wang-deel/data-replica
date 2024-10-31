include: "/looker/views/dbt_mobility/base/dim_mobility_document_types.view.lkml"
view: +dim_mobility_document_types {

##################
#------SETS------#
##################

#{
  set: visa_detail {
    fields: [document_type_name
      ]
  }

  set: country_detail {
    fields: [
      country
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_visas {
    type: count_distinct
    sql: ${document_type_name} ;;
    drill_fields: [visa_detail*]
    description: "Measure for the number of visa types"
  }

  measure: number_eor_visas {
    type: count_distinct
    sql: case when ${visa_supports_eor} then ${document_type_name} end ;;
    drill_fields: [visa_detail*]
    description: "Measure for the number of visas that support EOR sponsorship"
  }

  measure: number_standalone_visas {
    type: count_distinct
    sql: case when ${visa_supports_standalone} then ${document_type_name} end  ;;
    drill_fields: [visa_detail*]
    description: "Measure for the number of visas that support Standalone sponsorship"
  }

  measure: number_self_sponsor_visas {
    type: count_distinct
    sql: case when ${visa_supports_self_sponsored} then ${document_type_name} end   ;;
    drill_fields: [visa_detail*]
    description: "Measure for the number of visas that support Standalone sponsorship"
  }

  measure: number_countries {
    type: count_distinct
    sql: ${country} ;;
    drill_fields: [country_detail*]
    description: "Measure for the distinct number of countries"
  }

  measure: number_countries_eor {
    type: count_distinct
    sql: case when ${country_eor_visa_supports} > 0 then ${country} end ;;
    drill_fields: [country_detail*]
    description: "Measure for the distinct number of countries that support EOR sponsored visas"
  }

  measure: number_countries_standalone {
    type: count_distinct
    sql: case when ${country_standalone_visa_supports} > 0 then ${country} end ;;
    drill_fields: [country_detail*]
    description: "Measure for the distinct number of countries that support Standalone sponsored visas"
  }

  measure: number_countries_self_sponsor {
    type: count_distinct
    sql: case when ${country_self_sponsor_visa_supports} > 0 then ${country} end ;;
    drill_fields: [country_detail*]
    description: "Measure for the distinct number of countries that support Self sponsored visas"
  }

}
