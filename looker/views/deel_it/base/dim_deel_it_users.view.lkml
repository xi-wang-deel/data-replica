view: dim_deel_it_users {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.dim_deel_it_users
   -- if prod -- analytics.deel_it.dim_deel_it_users
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan Sng' ;;
## Created date:14/02/25;;
## Updated date:11/06/25;;
## Description:'Deel IT users dimension table';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: deel_profile_uuid {
    label: "Deel Manager Profile ID"
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_profile_uuid ;;
    description: "Manager profile UUID for the Deel platform"
  }

  dimension: deel_hris_profile_uuid {
    label: "Deel Worker Profile ID"
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_hris_profile_uuid ;;
    description: "Worker profile UUID for the Deel platform"
  }

  dimension: worker_id {
    label: "Deel Worker ID"
    type: number
    group_label: "IDs"
    sql: ${TABLE}.worker_id ;;
    description: "Public Worker ID for the Deel platform"
  }

  dimension: organization_id {
    label: "Organization ID"
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Legacy Hofy organization uuid"
  }

  dimension: user_id {
    primary_key: yes
    label: "User ID"
    group_label: "IDs"
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Legacy Hofy user uuid"
  }

  dimension: user_name {
    type: string
    label: "User Name"
    group_label: "User"
    sql: ${TABLE}.user_name ;;
    description: "Users full name in proper case"
  }

  dimension: zendesk_id {
    type: number
    label: "Zendesk User ID"
    group_label: "IDs"
    sql: ${TABLE}.zendesk_id ;;
    description: "Legacy Hofy zendesk user id"
  }

  dimension: country_code {
    type: string
    label: "User Country Code"
    group_label: "User"
    sql: ${TABLE}.country_code ;;
    description: "Two digit ISO country code for the users declared home address"
  }

  dimension: country_name {
    type: string
    label: "User Country Name"
    group_label: "User"
    sql: ${TABLE}.country_name ;;
    description: "Country name for the users declared home address"
  }

  dimension: work_email_address {
    type: string
    label: "User Work Email Address"
    group_label: "User"
    sql: ${TABLE}.work_email_address ;;
    description: "Users latest work email address"
  }

  dimension: personal_email_address {
    type: string
    label: "User Personal Email Address"
    group_label: "User"
    sql: ${TABLE}.personal_email_address ;;
    required_access_grants: [pii_field_access]
    description: "Users latest personal email address — this was exposed so that we can contact users before they join for device delivery or after they have left for collection "
  }

  dimension: email_target {
    type: string
    label: "User Email Target"
    group_label: "User"
    sql: ${TABLE}.email_target ;;
    description: "When emailing the user should we email their work email, personal email or both."
  }

  dimension: hardware_allowance_amount {
    type: number
    label: "Hardware Allowance Amount"
    group_label: "Hardware Policies"
    sql: ${TABLE}.hardware_allowance_amount ;;
    description: "Total budget allowance for the user"
  }

  dimension: hardware_allowance_currency {
    type: string
    label: "Hardware Allowance Currency"
    group_label: "Hardware Policies"
    sql: ${TABLE}.hardware_allowance_currency ;;
    description: "Currency for hardware_allowance_amount"
  }

  dimension: hardware_policy_name {
    type: string
    label: "Hardware Policy Name"
    group_label: "Hardware Policies"
    sql: ${TABLE}.hardware_policy_name ;;
    description: "Name of the hardware policy for this user. Often used to denote team specific hardware rules, e.g. people in engineering get better spec machines."
  }

  dimension: organization_name {
    type: string
    label: "Organization Name"
    group_label: "User"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization to which this user belongs. Each user can only belong to one organization."
  }

  dimension: region {
    type: string
    label: "Region"
    group_label: "User"
    sql: ${TABLE}.region ;;
    description: "Geographic region where the user lives. Can be US,UK,EU,RoW (Rest of World)"
  }

  dimension: state {
    type: string
    label: "State"
    group_label: "User"
    sql: ${TABLE}.state ;;
    description: "State the user lives in. Primarily used for US states for tax reasons."
  }

  dimension: work_email_domain {
    type: string
    label: "Work Email Domain"
    group_label: "User"
    sql: ${TABLE}.work_email_domain ;;
    description: "Email domain for the user, used to dedupe organizations"
  }

  dimension: budget_used {
    type: number
    label: "Budget Used"
    group_label: "Hardware Policies"
    sql: ${TABLE}.budget_used ;;
    description: "Current amount of allocated budget used to place contracts"
  }

  dimension: dse_completed {
    type: yesno
    label: "DSE Completed"
    group_label: "Hardware Policies"
    sql: ${TABLE}.dse_completed ;;
    description: "Whether the user has completed a DSE (workstation safety) assessment"
  }

  dimension: has_been_equipped {
    type: yesno
    label: "Has Been Equipped"
    group_label: "Service Uptake"
    sql: ${TABLE}.has_been_equipped ;;
    description: "Whether this user has even been issued any equipment by hofy"
  }

  dimension: has_been_equipped_with_laptop {
    type: yesno
    label: "Has Been Equipped with a Laptop"
    group_label: "Service Uptake"
    sql: ${TABLE}.has_been_equipped_with_laptop ;;
    description: "Whether this user has even been issued a laptop by hofy"
  }

  dimension: has_logged_on {
    type: yesno
    label: "Has Logged In"
    group_label: "Service Uptake"
    sql: ${TABLE}.has_logged_on ;;
    description: "Whether the user has ever logged in. Some customers do not allow users to order theiown equipment and instead get the manager to do it."
  }

  dimension: has_logged_on_more_then_once {
    type: yesno
    label: "Has Logged In More Than Once"
    group_label: "Service Uptake"
    sql: ${TABLE}.has_logged_on_more_then_once ;;
    description: "Whether the user has logged in more than once. Used to track engagement."
  }

  dimension: is_core {
    type: yesno
    label: "Is a Core Country"
    group_label: "User"
    sql: ${TABLE}.is_core ;;
    description: "Whether the user resides in a core country"
  }

  dimension: is_manager {
    type: yesno
    label: "Is a Manager"
    group_label: "User"
    sql: ${TABLE}.is_manager ;;
    description: "Whether the user has the ability to order on behalf of other people or approve other peoples orders."
  }

  dimension: is_offboarded {
    type: yesno
    label: "Is Offboarded"
    group_label: "User"
    sql: ${TABLE}.is_offboarded ;;
    description: "Whether the user has been offboarded from the platform."
  }

  dimension: seat_policy_type {
    type: string
    label: "Seat Policy Type"
    group_label: "Hardware Policies"
    sql: ${TABLE}.seat_policy_type ;;
    description: "What type of seat the worker was assigned (paid or free)"
  }

  dimension_group: created_date {
    type: time
    label: "User Created"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_date ;;
    description: "When the users account was created"
  }

  dimension_group: employee_start_date {
    type: time
    label: "Employee Started"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employee_start_date ;;
    description: "The date they started work for their organization. Used for new starters to track if we got their laptop to them before their first day in the job."
  }

  dimension_group: first_dse_submission_date {
    type: time
    label: "DSE First Submission"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_dse_submission_date ;;
    description: "First date they completed a DSE assessment"
  }

  dimension_group: lastest_dse_submission_date {
    type: time
    label: "DSE Latest Submission"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.lastest_dse_submission_date ;;
    description: "Last date they completed a DSE assessment"
  }

  dimension_group: offboarded_date {
    type: time
    label: "User Offboarded"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.offboarded_date ;;
    description: "Date when the user was offboarded"
  }

  dimension_group: user_first_contract_date {
    type: time
    label: "User First Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_first_contract_date ;;
    description: "Creation date of the users first contract. Indicates the first time they had an equipment order approved."
  }

  dimension_group: user_first_laptop_contract_date {
    type: time
    label: "User First Laptop Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_first_laptop_contract_date ;;
    description: "Creation date of the users first laptop contract. This is when the user first orders a laptop, not necessarily when it was delivered to them."
  }

  dimension_group: user_last_laptop_contract_end_date {
    type: time
    label: "User Last Laptop Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_last_laptop_contract_end_date ;;
    description: "End date of the users most recent laptop contract"
  }

  dimension_group: first_login_at {
    type: time
    label: "First Login"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_login_at ;;
    description: "Timestamp when the user first logged in"
  }

  dimension_group: last_login_at {
    type: time
    label: "Last Login"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_login_at ;;
    description: "Timestamp when the user last logged in"
  }

  dimension_group: offboarded_at {
    type: time
    label: "Offboarded"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.offboarded_at ;;
    description: "Timestamp when the user was offboarded"
  }

#}

}
