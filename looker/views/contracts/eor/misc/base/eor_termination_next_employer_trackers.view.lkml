view: eor_termination_next_employer_trackers {
  sql_table_name:
   -- if dev -- dev_analytics.eor.eor_termination_next_employer_trackers
   -- if prod -- analytics.eor.eor_termination_next_employer_trackers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:11/27/24;;
## Updated date:11/27/24;;
## Description:'This view contains all the interactions with the feature Take Deel to your next Employer.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: next_employer_tracker_id {
    type: number
    sql: ${TABLE}.next_employer_tracker_id ;;
    description: "Unique identifier for the Next Employer Tracker event"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR Contract ID of contract using this feature"
  }

  dimension: referral_invitation_id {
    type: number
    sql: ${TABLE}.referral_invitation_id ;;
    description: "External key to public schema referral invitations"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Organization name for the employee next company"
  }

  dimension: organization_website {
    type: string
    sql: ${TABLE}.organization_website ;;
    description: "Organization website for the employee next company"
  }

  dimension: next_contact_name {
    type: string
    sql: ${TABLE}.next_contact_name ;;
    description: "Contact name for the next employer"
  }

  dimension: next_contact_email {
    type: string
    sql: ${TABLE}.next_contact_email ;;
    description: "Contact email for the next employer"
  }

  dimension: reward_method {
    type: string
    sql: ${TABLE}.reward_method ;;
    description: "The incentive payment method offered to the employee (if any)"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the form"
  }

  dimension: feedback_rating {
    type: string
    sql: ${TABLE}.feedback_rating ;;
    description: "Employee rating of Deel at the moment of termination"
  }

  dimension: feedback_comment {
    type: string
    sql: ${TABLE}.feedback_comment ;;
    description: "Additional comment feedback on Deel"
  }

  dimension: reason_for_leaving {
    type: string
    sql: ${TABLE}.reason_for_leaving ;;
    description: "Additional comments on why employee decided to leave current employer"
  }

  dimension: employee_personal_email {
    type: string
    sql: ${TABLE}.employee_personal_email ;;
    description: "Personal email to contact the employee through"
  }

  dimension: reward_amount {
    type: number
    sql: ${TABLE}.reward_amount ;;
    description: "Tracking the incentive offer amount made to the employee (if any)"
  }

  dimension: has_employee_shared_contact {
    type: yesno
    sql: ${TABLE}.has_employee_shared_contact ;;
    description: "Boolean field to determine if the contracts has shared employee"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record was updated."
  }

#}

}