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

  measure: forms_submitted_unique {
    label: "Forms Submitted # - Unique"
    group_label: "Form Submissions"
    type: count_distinct
    sql: ${fact_calcom_routing_form_submissions.form_submission_id} ;;
    description: "Counts every distinct form submissions."
  }

  measure: forms_submitted_calcom_method {
    label: "Forms Submitted # - cal.com Method"
    group_label: "Form Submissions"
    type: count_distinct
    sql: ${fact_calcom_routing_form_submissions.email_date_id} ;;
    description: "Counts distinct form submissions per email per day. Multiple submissions by the same email on a single day count as one."
  }


  measure: bookings_unique {
    label: "Bookings # - Unique"
    group_label: "Bookings"
    type: count_distinct
    sql: ${fact_calcom_bookings.booking_id} ;;
    description: "Counts every distinct bookings."
  }

  measure: bookings_calcom_method {
    label: "Bookings # - cal.com Method"
    group_label: "Bookings"
    type: count_distinct
    sql: case when ${fact_calcom_bookings.booking_id} is not null then ${fact_calcom_routing_form_submissions.email_date_id} else null end;;
    description: "Counts distinct bookings per email per day. Multiple bookings by the same email on a single day count as one."
  }

  measure: avg_booking_duration{
    label: "Booking Duration Average"
    group_label: "Bookings"
    type: average
    value_format: "[hh]:mm:ss"
    sql: ${fact_calcom_bookings.duration_in_seconds} / 86400.0 ;;
    description: "Average duration for the aggregated bookings"
  }

  measure: median_booking_duration{
    label: "Booking Duration Median "
    group_label: "Bookings"
    type: median
    value_format: "[hh]:mm:ss"
    sql: ${fact_calcom_bookings.duration_in_seconds} / 86400.0 ;;
    description: "Median duration for the aggregated bookings"
  }

#}

#ratios{

  measure: booking_rate_unique {
    label: "Bookings Rate % - Unique"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${bookings_unique}/NULLIF(${forms_submitted_unique},0) ;;
    description: "% of unique form submissions with a valid booking."
  }

  measure: booking_rate_calcom_method {
    label: "Bookings Rate % - cal.com Method"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${bookings_calcom_method}/NULLIF(${forms_submitted_calcom_method},0) ;;
    description: "% of form submissions per email per day that resulting in a valid booking."
  }

  measure: drop_off_rate_unique {
    label: "Drop-off Rate % - Unique"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: 1 - NULLIF(${booking_rate_unique},0) ;;
    description: "% of unique form submissions without a valid booking"
  }

  measure: drop_off_rate_calcom_method {
    label: "Drop-off Rate % - cal.com Method"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: 1 - NULLIF(${booking_rate_calcom_method},0) ;;
    description: "% of form submissions per email per day without a valid booking."
  }

#}

}
