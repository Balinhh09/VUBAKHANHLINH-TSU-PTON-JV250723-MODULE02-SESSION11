create table RecurringTransactions(
	recurringID int primary key auto_increment,
    fromAccountID int not null,
    toAccountID int not null,
    amount decimal(10,2),
    startDate datetime,
    frequency varchar(50),
    nextTransactionDate datetime,
    
    foreign key (fromAccountID) references accounts(accountID),
    foreign key (toAccountID) references accounts(accountID)
);

insert into RecurringTransactions(
		fromAccountID,
        toAccountID,
        amount,
        startDate,
        frequency,
        nextTransactionDate
) values (2,1,700.00,'2025-04-23','monthly',now());
        

delimiter //
create procedure sp_execute_recurring_transfer(in p_recurring_id int)
begin
	declare _from_id int;
    declare _to_id int;
    declare _amount decimal(10,2);
    declare _frequency varchar(50);

	declare current_balance decimal(10,2);
    declare next_date datetime;
    
    select fromAccountID,
		   toAccountID,
           amount,
           frequency
	into _from_id,
		 _to_id,
         _amount,
         _frequency
	from RecurringTransactions
    where recurringID = p_recurring_id;
    
    start transaction;
    
    select balance into current_balance
    from Accounts
    where accountID = _from_id
    for update;
    
    if current_balance < _amount then
		rollback;
		signal sqlstate '45000' set message_text
		= ' Lỗi giao dịch: Số dư trong tài khoản không đủ.';
    else
		update Accounts
        set balance = balance - _amount
        where accountID = _from_id;
        
        update Accounts
        set balance = balance + _amount
        where accountID = _to_id;
        
        insert into Transactions(fromAccountID,toAccountID,amount)
        values (_from_id,_to_id,_amount);
        
        set next_date = 
			case _frequency
            when 'Daily' THEN DATE_ADD(NOW(), INTERVAL 1 DAY)
            WHEN 'Weekly' THEN DATE_ADD(NOW(), INTERVAL 1 WEEK)
			WHEN 'Monthly' THEN DATE_ADD(NOW(), INTERVAL 1 MONTH)
			WHEN 'Yearly' THEN DATE_ADD(NOW(), INTERVAL 1 YEAR)
			ELSE DATE_ADD(NOW(), INTERVAL 1 MONTH)
            end;
		
        update RecurringTransactions
        set nextTransactionDate = next_date
        where recurringID = p_recurring_id;
        
        commit;
	end if;
end //
delimiter ;

call sp_execute_recurring_transfer(1);

select * from RecurringTransactions where recurringID = 1;
    