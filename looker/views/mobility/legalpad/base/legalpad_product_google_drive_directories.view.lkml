view: legalpad_product_google_drive_directories {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.legalpad_product_google_drive_directories
   -- if prod -- analytics.mobility.legalpad_product_google_drive_directories
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/17/25;;
## Updated date:02/17/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: directory_id {
    type: number
    sql: ${TABLE}.directory_id ;;
    primary_key: yes
    description: "unique id for the record"
  }

  dimension: case_id {
    type: number
    sql: ${TABLE}.case_id ;;
    description: "unique id for the case"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "unique id for the user"
  }

  dimension: section_id {
    type: number
    sql: ${TABLE}.section_id ;;
    description: "unique id for the section"
  }

  dimension: petitioner_id {
    type: number
    sql: ${TABLE}.petitioner_id ;;
    description: "unique id for the petitioner"
  }

  dimension: token {
    type: string
    sql: ${TABLE}.token ;;
    description: "token of the drive link"
  }

  dimension: parent_token {
    type: string
    sql: ${TABLE}.parent_token ;;
    description: "parent token of the drive link"
  }

  dimension: parent_link {
    type: string
    sql: concat('https://drive.google.com/drive/folders/', ${TABLE}.parent_token) ;;
    description: "parent drive link"
  }

  dimension: link {
    type: string
    sql: concat('https://drive.google.com/drive/folders/', ${TABLE}.token) ;;
    description: "drive link"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "name of the document requested"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "timestamp for record creation"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "timestamp for record last update"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "timestamp for record deletion"
  }

#}

}
