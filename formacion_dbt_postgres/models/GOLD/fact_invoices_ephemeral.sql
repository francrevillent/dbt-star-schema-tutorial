{{
	config(materialized='ephemeral')
}}

select 
        ( A.invoice_id::text || '_' ||
                A.invoice_line_id::text 
            ) as sk_invoices
        , A.invoice_id
        , coalesce(B.sk_customer, -1) as sk_customer
        , coalesce(C.sk_customer, -1) as sk_customer_short
        , coalesce(D.sk_employee, -1) as sk_employee
        , A.invoice_date
        , A.billing_address
        , A.billing_city
        , A.billing_country
        , A.total
        , A.invoice_line_id
        , coalesce(E.sk_track, -1) as sk_track
        , A.unit_price
        , A.quantity
        , A.total_invoice
        -- Campos de control
        , now() as created_at 
        , now() as updated_at 
    from {{ref("silver_fact._invoices")}} A 
    left join {{ref("dim_customer")}} B on ( A.customer_id = B.customer_id and ( 
                                                    ( A.invoice_date >= B.valid_from and A.invoice_date < B.valid_to ) 
                                                    or B.is_current = true 
                                                ) 
                                            )
    left join {{ref("dim_customer_short")}} C on ( A.customer_id = C.customer_id and ( 
                                                    ( A.invoice_date >= C.valid_from and A.invoice_date < C.valid_to ) 
                                                    or C.is_current = true  
                                                    ) 
                                                )
    left join {{ref("dim_employee")}} D on ( B.support_rep_id = D.employee_id and ( 
                                                ( A.invoice_date >= D.valid_from and A.invoice_date < D.valid_to ) 
                                                    or D.is_current = true 
                                                    ) 
                                                )
    left join {{ref("dim_track")}} E on ( A.track_id = E.track_id )



