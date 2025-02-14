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
## Created date:02/14/25;;
## Updated date:02/14/25;;
## Description:'Deel IT users dimension table';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: deel_profile_uuid {
    label: "Deel Manager Profile ID"
    type: string
    sql: ${TABLE}.deel_profile_uuid ;;
    description: "Manager profile UUID for the Deel platform"
  }

  dimension: deel_hris_profile_uuid {
    label: "Deel Worker Profile ID"
    type: string
    sql: ${TABLE}.deel_hris_profile_uuid ;;
    description: "Worker profile UUID for the Deel platform"
  }

  dimension: organization_id {
    label: "Organization ID"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Legacy Hofy organization uuid"
  }

  dimension: user_id {
    primary_key: yes
    label: "User ID"
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Legacy Hofy user uuid"
  }

  dimension: user_name {
    type: string
    label: "User Name"
    sql: ${TABLE}.user_name ;;
    description: "Users full name in proper case"
  }

  dimension: zendesk_id {
    type: number
    label: "Zendesk User ID"
    sql: ${TABLE}.zendesk_id ;;
    description: "Legacy Hofy zendesk user id"
  }

  dimension: country_code {
    type: string
    label: "User Country Code"
    sql: ${TABLE}.country_code ;;
    description: "Two digit ISO country code for the users declared home address"
  }

  dimension: country_name {
    type: string
    label: "User Country Name"
    sql: ${TABLE}.country_name ;;
    description: "Country name for the users declared home address"
  }

  dimension: email_address {
    type: string
    label: "User Email Address"
    sql: ${TABLE}.email_address ;;
    description: "Users latest work email address"
  }

  dimension: email_target {
    type: string
    label: "User Email Target"
    sql: ${TABLE}.email_target ;;
    description: "When emailing the user should we email their work email, personal email or both."
  }

  dimension: email_type {
    type: string
    label: "User Email Type"
    sql: ${TABLE}.email_type ;;
    description: "Type of email address - always work here. In the hofy platform users could enter both work and personal email addresses. Personal email addresses are used before start and after end of employment for equipment delivery and collection arrangement."
  }

  dimension: hardware_allowance_amount {
    type: number
    label: "Hardware Allowanve Amount"
    sql: ${TABLE}.hardware_allowance_amount ;;
    description: "Total budget allowance for the user"
  }

  dimension: hardware_allowance_currency {
    type: string
    label: "Hardware Allowance Currency"
    sql: ${TABLE}.hardware_allowance_currency ;;
    description: "Currency for hardware_allowance_amount"
  }

  dimension: hardware_policy_name {
    type: string
    label: "Hardware Policy Name"
    sql: ${TABLE}.hardware_policy_name ;;
    description: "Name of the hardware policy for this user. Often used to denote team specific hardware rules, e.g. people in engineering get better spec machines."
  }

  dimension: organization_name {
    type: string
    label: "Organization Name"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization to which this user belongs. Each user can only belong to one organization."
  }

  dimension: region {
    type: string
    label: "Region"
    sql: ${TABLE}.region ;;
    description: "Geographic region where the user lives. Can be US,UK,EU,RoW (Rest of World)"
  }

  dimension: state {
    type: string
    label: "State"
    sql: ${TABLE}.state ;;
    description: "State the user lives in. Primarily used for US states for tax reasons."
  }

  dimension: work_email_domain {
    type: string
    label: "Work Email Domain"
    sql: ${TABLE}.work_email_domain ;;
    description: "Email domain for the user, used to dedupe organizations"
  }

  dimension: budget_used {
    type: number
    label: "Budget Used"
    sql: ${TABLE}.budget_used ;;
    description: "Current amount of allocated budget used to place contracts"
  }

  dimension: dse_completed {
    type: yesno
    label: "DSE Completed"
    sql: ${TABLE}.dse_completed ;;
    description: "Whether the user has completed a DSE (workstation safety) assessment"
  }

  dimension: has_been_equipped {
    type: yesno
    label: "Has Been Equipped"
    sql: ${TABLE}.has_been_equipped ;;
    description: "Whether this user has even been issued any equipment by hofy"
  }

  dimension: has_been_equipped_with_laptop {
    type: yesno
    label: "Has Been Equipped with a Laptop"
    sql: ${TABLE}.has_been_equipped_with_laptop ;;
    description: "Whether this user has even been issued a laptop by hofy"
  }

  dimension: has_logged_on {
    type: yesno
    label: "Has Logged In"
    sql: ${TABLE}.has_logged_on ;;
    description: "Whether the user has ever logged in. Some customers do not allow users to order theiown equipment and instead get the manager to do it."
  }

  dimension: has_logged_on_more_then_once {
    type: yesno
    label: "Has Logged In More Than Once"
    sql: ${TABLE}.has_logged_on_more_then_once ;;
    description: "Whether the user has logged in more than once. Used to track engagement."
  }

  dimension: is_core {
    type: yesno
    label: "Is a Core Country"
    sql: ${TABLE}.is_core ;;
    description: "Whether the user resides in a core country"
  }

  dimension: is_manager {
    type: yesno
    label: "Is a Manager"
    sql: ${TABLE}.is_manager ;;
    description: "Whether the user has the ability to order on behalf of other people or approve other peoples orders."
  }

  dimension: is_offboarded {
    type: yesno
    label: "Is Offboarded"
    sql: ${TABLE}.is_offboarded ;;
    description: "Whether the user has been offboarded from the platform."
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
