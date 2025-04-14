# place holder view for lateral flatten sql to explode keywords column
view: account_user_event_history {
  dimension: event {
    hidden: yes
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${TABLE}.value;;
  }

  dimension: event_action {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_action::string;;
  }

  dimension: event_category {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_category::string;;
  }

  dimension: event_label {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_label::string;;
  }

  dimension: event_score {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_score::string;;
  }

  dimension: event_engagement_level {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_engagement_level::string;;
  }

  dimension: event_products_of_interest {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_products_of_interest::string;;
  }

  dimension: event_at {
    type: string
    # explicit cast to string otherwise the value will be double quoted
    sql: ${event}:event_at::timestamp;;
  }
}
