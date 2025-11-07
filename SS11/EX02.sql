create table Budgets(
	budgetID int primary key auto_increment,
    accountID int not null,
    amount decimal(10,2),
    month varchar(20),
    
    foreign key (accountID) references Accounts(accountID)
);

insert into Budgets(accountID,amount,month) values
(1,2100.00,'2025-11'),
(2,2800.00,'2025-11');

create table Expenses(
	expenseID int primary key auto_increment,
	accountID int not null,
	amount decimal(10,2),
	expenseDate datetime default current_timestamp,
	description varchar(255),
        
	foreign key (accountID) references Accounts(accountID)
);
    
delimiter //
create procedure sp_expense_money(in p_accountID int,
									 p_amount decimal(10,2),
                                     p_description varchar(255))
begin
	declare current_balance decimal(10,2);
    declare current_month varchar(20);
    
    set current_month = DATE_FORMAT(NOW(), '%Y-%m');

	start transaction;
    
    select balance into current_balance
    from Accounts
    where accountID = p_accountID
    for update;
    
    if current_balance <= p_amount then
		rollback;
		signal sqlstate '45000' set message_text 
        = 'Lỗi giao dịch: Số dư trong tài khoản không đủ.';
	else
		update Accounts
        set balance = balance - p_amount
        where accountID = p_accountID;
        
        insert into Expenses(accountID,amount,description)
        values
        (p_accountID,p_amount,p_description);
        
        update Budgets
        set amount = amount - p_amount
        where accountID = p_accountID
        and month = current_month;
        
        commit;
	end if;
end //
delimiter ;

call sp_expense_money(2,300.00,'Mua sách');

select *
from Expenses;

call sp_expense_money(1,300.00,'Mua quần áo');