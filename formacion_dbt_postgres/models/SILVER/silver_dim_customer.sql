select 
	A.customer_id,
    A.first_name,
    A.last_name,
    A.company,
    A.address,
    A.city,
    A.state,
    A.country,
    A.postal_code,
    A.phone,
    A.fax,
    A.email,
    A.support_rep_id
    , B.first_name as support_first_name
    , B.last_name  as support_last_name
    , B.title as support_tittle
    , B.reports_to as support_reports_to_id
    , B.reports_to_last_name as support_reports_to_last_name
    , B.reports_to_first_name as support_reports_to_first_name
    , B.reports_to_title as support_reports_to_title
from {{ref("base_bronze_customer")}} A 
left join {{ref("silver_dim_employee")}} B on ( A.support_rep_id = B.employee_id  )