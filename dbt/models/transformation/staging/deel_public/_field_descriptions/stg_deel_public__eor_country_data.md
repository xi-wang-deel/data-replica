# stg_deel_public__eor_country_data

{% docs stg_deel_public__eor_country_data__is_foreign_currency_allowed %}
Whether clients are able to create contracts using different currency to local currency
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_ea_wet_ink_signature_required %}
Flag indicating if a wet ink signature is required for EA (Employee Agreement) in the EOR Country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__country_code %}
ISO 2 alpha country code
{% enddocs %}

{% docs stg_deel_public__eor_country_data__hiring_guide_country_name %}
Country name in Hiring Guide. Lowercase.
{% enddocs %}

{% docs stg_deel_public__eor_country_data__expected_registration_date_rule_type %}
Define the rule used to calculate expected registration date for the EOR Country. Can be “CUTOFF_DATE_CYCLE”, “DAYS_AFTER_SIGNATURE”, “DAYS_AFTER_START_DATE” or “DAYS_BEFORE_START_DATE”
{% enddocs %}

{% docs stg_deel_public__eor_country_data__definite_contract %}
Determines whether we support definite contracts in the EOR Country or not
{% enddocs %}

{% docs stg_deel_public__eor_country_data__adjustments_information_box %}
Country-specific information for adjustments expenses box
{% enddocs %}

{% docs stg_deel_public__eor_country_data__standard_day_work_hours %}
Standard work hours in a day in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_day_work_hours %}
Maximum work hours in a day in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__standard_week_work_days %}
Standard work days per week in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_week_work_days %}
Maximum number of working days in a week in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_sick_days %}
Minimum possible sick days allowed in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_sick_days %}
Maximum number of sick days in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_probation %}
Minimum probation period in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_probation %}
Maximum probation period in days in the EOR Country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__insurance_fee %}
Country-scoped Insurance Fee. TO DO: validate if this field is still accurate.
{% enddocs %}

{% docs stg_deel_public__eor_country_data__onboarding_time_frame %}
Onboarding time frame in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_holiday %}
Minimum number of holidays in a rolling year in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_holidays_yearly_rollover %}
Maximum number of holidays in a rolling year in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_salary %}
Minimum possible salary in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_salary %}
Maximum salary in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__expected_registration_date_offset_in_days %}
Complement to the rule used to calculate Expected registration date. Is the number of days.
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_part_time_probation %}
Minimum probation period for part-time employees in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__max_part_time_probation %}
Maximum probation period for part-time contracts in days in the EOR Country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__vat_percentage %}
VAT Percentage in EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_part_time_holiday %}
Minimum number of holidays for part-time employees in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__maximum_limitation %}
Maximum number of months that a definite contract can last for in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__min_part_time_holiday_type %}
Rule type of holiday for part time employees in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_active %}
Whether row contains an active version of EOR country data
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_reduction_allowed %}
Indicates whether the EOR country allows reduction or not
{% enddocs %}

{% docs stg_deel_public__eor_country_data__updated_at %}
When EOR country data was last updated
{% enddocs %}

{% docs stg_deel_public__eor_country_data__country_data_id %} 
primary key id of the country 
{% enddocs %}

{% docs stg_deel_public__eor_country_data__foreign_currency_management_fee_usd %}
Deel Management fee for foreign currency EOR contracts in USD 
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_foreign_currency_management_fee_required %}
Whether foreign currency fee is required 
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_incentive_plan_allowed %}
Flag indicating whether or not incentive plan is allowed in the EOR country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__odp_payment_processing_sla %}
Number of days estimated between PRM requests the payment (payout) to payment is made.
{% enddocs %}

{% docs stg_deel_public__eor_country_data__odp_payment_settlement_sla %}
Number of days estimated between payment is made to money arrives in the employee’s bank account.
{% enddocs %}

{% docs stg_deel_public__eor_country_data__odp_payroll_processing_sla %}
Number of days estimated between client request to PRM issues the invoice.
{% enddocs %}

{% docs stg_deel_public__eor_country_data__life_insurance_fee_usd %}
Life insurance benefit fee in USD
{% enddocs %}

{% docs stg_deel_public__eor_country_data__healthcare_fee_usd %}
Healthcare benefit fee in USD
{% enddocs %}

{% docs stg_deel_public__eor_country_data__pension_fee_usd %}
Pension benefit fee in USD
{% enddocs %}

{% docs stg_deel_public__eor_country_data__meal_voucher_fee_usd %}
Meal voucher benefit fee in USD
{% enddocs %}

{% docs stg_deel_public__eor_country_data__supported_foreign_currencies %}
Foreign Currencies Supported
{% enddocs %}