view: fact_wiki_page_feedbacks {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.fact_wiki_page_feedbacks
   -- if prod -- analytics.deel_wiki.fact_wiki_page_feedbacks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/19/24;;
## Updated date:06/19/24;;
## Description:'This model is the mart layer for wiki users page feedbacks details.';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: page_feedback_id {
    group_label: "1 - Feedback Details"
    primary_key: yes
    type: number
    sql: ${TABLE}.page_feedback_id ;;
    description: "Table Primary Key"
  }

  dimension: page_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_id ;;
    html: <a href="https://wiki.deel.network/i/{{ value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "The unique identifier of the page to which the feedback is related. This helps in associating the feedback with the specific page."
  }

  dimension: user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "The unique identifier of the user who provided the feedback. This field links the feedback to the particular user who submitted it."
  }

  dimension: page_feedback_submitter_name {
    label: "Feedback Submitter Name"
    group_label: "1 - Feedback Details"
    type: string
    sql: ${TABLE}.page_feedback_submitter_name ;;
    description: "User Name"
  }

  dimension: page_feedback {
    group_label: "1 - Feedback Details"
    type: string
    sql: ${TABLE}.page_feedback ;;
    description: "The actual content of the feedback provided by the user. This field contains the textual feedback or comments from the user regarding the page."
  }

  dimension: feedback_resolution {
    group_label: "1 - Feedback Details"
    type: string
    sql: ${TABLE}.feedback_resolution ;;
    description: "Indicates the status of the feedback resolution, such as whether the feedback has been addressed, is pending, or resolved. This helps in tracking the resolution progress."
  }

  dimension: feedback_status {
    group_label: "1 - Feedback Details"
    type: string
    sql: ${TABLE}.feedback_status ;;
    description: "Represents the current status of the feedback, such as open, closed, or in progress. This field is used to track the lifecycle of the feedback."
  }

  dimension: page_feedback_rating {
    label: "Feedback Rating Score"
    group_label: "1 - Feedback Details"
    type: number
    sql: ${TABLE}.page_feedback_rating ;;
    description: "A numerical rating provided by the user along with their feedback. This rating is usually on a predefined scale (e.g., 1 to 5 stars) to indicate the user's satisfaction level."
  }

  dimension_group: page_feedback_created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.page_feedback_created_at ;;
    description: "The timestamp indicating when the feedback was created. This helps in understanding the timeframe when the feedback was submitted."
  }


#}

}
