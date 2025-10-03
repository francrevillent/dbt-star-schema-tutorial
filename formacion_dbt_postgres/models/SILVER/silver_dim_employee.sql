/*
    Esta dimensión contiene la información del empleado, quién es su superior y el nivel en la jerarquía de empleados siendo el 1 el jefe
*/

/*
    Las jerarquias se podria construir una macro personalizada para generar con un bucle los N niveles que queremos conseguir
*/
with employee as (
	select 
		A.employee_id
		, A.last_name
		, A.first_name
		, A.title
		, A.reports_to
		, B.last_name as reports_to_last_name
		, B.first_name  as reports_to_first_name
		, B.title as reports_to_title
		, A.birth_date
		, A.hire_date
		, A.address
		, A.city
		, A.state
		, A.country
		, A.postal_code
		, A.phone
		, A.fax
		, A.email
	from {{ref("base_bronze_employee")}} A 
	left join {{ref("base_bronze_employee")}} B on ( A.reports_to = B.employee_id )
), hierarchy_1 as (
	select 
		* 
		, 1 as hierarchy_level
	from employee 
	where reports_to is null 
), hierarchy_2 as (
	select 
		A.*
		, 2 as hierarchy_level
	from employee A
	join hierarchy_1 B on ( A.reports_to = B.employee_id  )
), hierarchy_3 as (
	select 
		A.*
		, 3 as hierarchy_level
	from employee A
	join hierarchy_2 B on ( A.reports_to = B.employee_id  )
), hierarchy_4 as (
	select 
		A.*
		, 4 as hierarchy_level
	from employee A
	join hierarchy_3 B on ( A.reports_to = B.employee_id  )
) 
select 
	* 
from hierarchy_1 
union 
select 
	* 
from hierarchy_2
union 
select 
	* 
from hierarchy_3 
union 
select 
	* 
from hierarchy_4


