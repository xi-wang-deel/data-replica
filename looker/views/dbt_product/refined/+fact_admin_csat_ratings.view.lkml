include: "/looker/views/dbt_product/base/fact_admin_csat_ratings.view.lkml"
view: +fact_admin_csat_ratings {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:11/28/23;;
## Updated date:11/28/23;;
## Description:'This table shows the CSAT reviews in Admin (not in the app)';;

#}

##################
#------SETS------#
##################



##################
#---CUSTOM DIMENSIONS---#
##################



##################
#----MEASURES----#
##################

#{

  measure: total_number_reviews {
    type: count_distinct
    sql: ${admin_product_review_id};;
    drill_fields: [rating_details*]
  }

  measure: number_of_good_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} ilike '%good%'
          then ${admin_product_review_id}
      end;;
    drill_fields: [rating_details*]
  }

  measure: number_of_neutral_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} ilike '%neutral%'
          then ${admin_product_review_id}
      end;;
    drill_fields: [rating_details*]
  }

  measure: number_of_bad_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} ilike '%bad%'
          then ${admin_product_review_id}
      end;;
    drill_fields: [rating_details*]
  }

  measure: CSAT_score {
    type: number
    value_format_name: percent_0
    sql: ${number_of_good_reviews} / nullif(${total_number_reviews},0);;
  }

#}

  }
