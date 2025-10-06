# stg_deel_credit_control__entity_credit_profiles

{% docs stg_deel_credit_control__entity_credit_profiles__insurance_buyer_id %}
SENSITIVE data - This is the number we will use to identify the client for insurance purposes max 12 digits
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__credit_report_metadata_id %}
Reference to the credit report metadata entity
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__entity_credit_profile_id %}
Primary key for the entity credit profiles table
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__legal_entity_id %}
Reference to the legal entity
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__organization_id %}
Reference to the Organization entity
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__business_name %}
SENSITIVE data - Registered company name/trading name of the business, or null if unknown.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__company_status %}
High-level status. Values include “ACTIVE”, “NON_ACTIVE”, “PENDING” and “OTHER”. 
Note - “PENDING” indicates that the entity has entered into a legal process such as insolvency or liquidation, 
 and “OTHER” indicates an unknown status.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__country %}
Country where the company is registered. Note: In creditsafe, the code PLC can be used here to search for companies of this type across all countries.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__credit_limit %}
SENSITIVE data - - Amount of credit advisable at any one time.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__credit_limit_currency %}
SENSITIVE data - The credit limit currency
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__credit_score %}
SENSITIVE data - - The current client score, accepted inputs, numbers and letters
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__days_beyond_term %}
SENSITIVE data - Days beyond term (DBT) is the average amount of days a company takes to pay suppliers
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__derogatory_legal_findings_count %}
Number of derogatory legal findings.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__insurance_amount %}
SENSITIVE data - Amount covered by insurance
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__is_active %}
Indicates if the company is economically active. There are null records because there are Undefined values
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__is_bankruptcy %}
Whether the company is bankrupt or not.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__registered_company_name %}
SENSITIVE data - Registered company name, the legal name of the company. For NonLtd companies this would include the Owner name (i.e. the legal name), or null if unknown.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__registration_number %}
SENSITIVE data - Company registration number.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__sic_code %}
Standard Industrial Classification (SIC) codes are numerical codes that categorize the industries that companies belong to based on their business activities
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__vat_registration_number %}
SENSITIVE data - Local VAT Number.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__letter_credit_score %}
Field holding the credit scores that come through as a letter, as the field holds both letters and numbers. Formatted to uppercase, only first letter in the string.
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__numerical_credit_score %}
Field holding the credit scores that come through as a numer, as the field holds both letters and numbers. 
{% enddocs %}

{% docs stg_deel_credit_control__entity_credit_profiles__is_credit_score_numeric %}
Flags if the credit score is numeric using regex
{% enddocs %}
