include: "../base/fact_calcom_routing_form_submissions.view.lkml"

view: +fact_calcom_routing_form_submissions {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:23/05/25;;
## Updated date:23/05/25;;
## Description:' Cal.com refined table to track form submissions. ';;

#}



##################
#----MEASURES----#
##################

#{

  measure: forms_submitted {
    label: "Forms Submitted #"
    group_label: "Form Submissions"
    type: count_distinct
    sql: ${fact_calcom_routing_form_submissions.form_submission_id} ;;
    description: "Number of forms submitted"
  }

  measure: bookings {
    label: "Bookings #"
    group_label: "Booking"
    type: count_distinct
    sql: ${fact_calcom_bookings.booking_id} ;;
    description: "Number of bookings"
  }

  measure: avg_booking_duration{
    label: "Booking Duration Average"
    group_label: "Booking"
    type: average
    value_format: "[hh]:mm:ss"
    sql: ${fact_calcom_bookings.duration_in_seconds} / 86400.0 ;;
    description: "Average duration for the aggregated bookings"
  }

  measure: median_booking_duration{
    label: "Booking Duration Median "
    group_label: "Booking"
    type: median
    value_format: "[hh]:mm:ss"
    sql: ${fact_calcom_bookings.duration_in_seconds} / 86400.0 ;;
    description: "Median duration for the aggregated bookings"
  }

#}

#ratios{

  measure: booking_rate {
    label: "Bookings Rate %"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${bookings}/NULLIF(${forms_submitted},0) ;;
    description: "% of form submissions with a valid booking"
  }

  measure: drop_off_rate {
    label: "Drop-off Rate %"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: 1 - NULLIF(${booking_rate},0) ;;
    description: "% of form submissions without a valid booking"
  }

#}

}
