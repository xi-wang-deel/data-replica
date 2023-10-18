
include: "/looker/views/dbt_product/base/dim_custom_termination_reasons.view.lkml"
view: +dim_custom_termination_reasons {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
    custom_termination_reason_id,
    hiring_types,
    name,
    created_at_date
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

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that are using custom terminations"
  }

  }
