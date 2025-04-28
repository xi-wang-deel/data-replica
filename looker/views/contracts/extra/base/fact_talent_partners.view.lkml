view: fact_talent_partners {
  sql_table_name:
   -- if dev -- dev_analytics.extras.fact_talent_partners
   -- if prod -- analytics.extras.fact_talent_partners
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:2024-08-23;;
## Updated date:2025-03-05;;
## Description:'This view contains Vendor / Deel Talent Partner data for the Deel Talent / VMS product';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: vendor_id {
    primary_key: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.vendor_id ;;
    description: "Pk of the table"
  }

  dimension: public_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: talent_partner_organization_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.talent_partner_organization_id ;;
    description: "If an organization became a vendor - we create record in vendor table with reference to the organization by organization_id. This is vendor record owner."
  }

  dimension: organization_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Id of organization with whom this talent partner working with"
  }

  dimension: acknowledged_by_profile_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.acknowledged_by_profile_id ;;
    description: "Profile id of the user who accepted Deel Talent T&Cs"
  }

  dimension: vendor_name {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.vendor_name ;;
    description: "The displayable name of vendor"
  }

  dimension: vendor_status {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.vendor_status ;;
    description: "Status of vendor§"
  }

  dimension: organization_vendor_status {
    group_label: "Organization data"
    type: string
    sql: ${TABLE}.organization_vendor_status ;;
    description: "Status of organization to vendor connection"
  }

  dimension: website_url {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.website_url ;;
    description: "Url of vendor website"
  }

  dimension: linkedin_url {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.linkedin_url ;;
    description: "Url of vendor linkedin account"
  }

  dimension: logo_url {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.logo_url ;;
    description: "Vendor public logo url"
  }

  dimension: public_email {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.public_email ;;
    description: "Public email address"
  }

  dimension: notification_email {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.notification_email ;;
    description: "Email address for system notifications"
  }

  dimension: vendor_description {
    group_label: "Vendor data"
    type: string
    sql: ${TABLE}.vendor_description ;;
    description: "Vendor description"
  }

  dimension: has_submitted_any_candidate {
    group_label: "Vendor data"
    type: yesno
    sql: ${TABLE}.has_submitted_any_candidate ;;
    description: "Returns true if this vendor has submitted one or more candidates so far."
  }

  dimension: is_vendor_visible {
    group_label: "Vendor data"
    type: yesno
    sql: ${TABLE}.is_vendor_visible ;;
    description: "Flag to show/hide vendor to the client."
  }

  dimension: count_of_requisitions_w_candidates {
    group_label: "Vendor data"
    type: number
    sql: ${TABLE}.count_of_requisitions_w_candidates ;;
    description: "Total number of requisitions submitted by the Vendor with at least one candidate"
  }

  dimension: count_of_active_requisitions {
    group_label: "Vendor data"
    type: number
    sql: ${TABLE}.count_of_active_requisitions ;;
    description: "Number of active requisitions submitted by the Vendor."
  }

  dimension: count_of_requisitions {
    group_label: "Vendor data"
    type: number
    sql: ${TABLE}.count_of_requisitions ;;
    description: "Total number of requisitions submitted by the Vendor"
  }

  dimension_group: created_at {
    group_label: "Vendor dates"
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
    description: "Timestamp of vendor creation"
  }

  dimension_group: updated_at {
    group_label: "Vendor dates"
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
    description: "Timestamp of update"
  }

  dimension_group: acknowledged_at {
    group_label: "Vendor dates"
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
    sql: ${TABLE}.acknowledged_at ;;
    description: "Timestamp when vendor accepted Deel Talent T&Cs"
  }

  dimension_group: organization_vendor_status_updated_at {
    group_label: "Vendor dates"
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
    sql: ${TABLE}.organization_vendor_status_updated_at ;;
    description: "Timestamp when the record is updated"
  }

#}

}
