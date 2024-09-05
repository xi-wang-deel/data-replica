include: "/looker/views/dbt_mobile_app/base/mobile_app_ratings.view.lkml"
view: +mobile_app_ratings {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [review_id,
            rating,
            review]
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

  measure: number_reviews {
    type: count_distinct
    sql: ${review_id} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of reviews"
  }

  measure: average_rating {
    type: average
    sql: ${rating} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of reviews"
  }


}
