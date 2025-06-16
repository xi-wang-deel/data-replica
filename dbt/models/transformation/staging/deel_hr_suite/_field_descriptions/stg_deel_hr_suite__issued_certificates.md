# stg_deel_hr_suite__issued_certificates

{% docs stg_deel_hr_suite__issued_certificates__issued_certificates_id %}
Primary Key
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__assignment_id %}
Foreign key referencing the Assignment table
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__organization_id %}
Reference to the organization
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__certifiable_id %}
Certifiable Record ID for this IssuedCertificate e.g Journey Id
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__revoked_by_hris_organization_user_id %}
The HRIS org user who revoked the issued certificate
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__received_by_hris_organization_user_id %}
The HRIS org user who received the issued certificate
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__certificate_id %}
Reference to the certificate being issued
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__issued_by_hris_organization_user_id %}
The HRIS org user who issued the certificate manually
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__certifiable_type_slug %}
Certifiable Type Slug for this IssuedCertificate referencing to record e.g Journey
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__issued_at %}
DateTime when the IssuedCertificate was revoked
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__created_at %}
Creation time for record
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__revoked_at %}
DateTime when the IssuedCertificate was revoked
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__expires_at %}
Expiration date of the IssuedCertificate
{% enddocs %}

{% docs stg_deel_hr_suite__issued_certificates__updated_at %}
Last updation time
{% enddocs %}
