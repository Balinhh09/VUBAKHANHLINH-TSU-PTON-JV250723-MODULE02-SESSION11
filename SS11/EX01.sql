create database Session11;
use Session11;

create table Accounts(
	accountID int primary key auto_increment,
    balance decimal(10,2) check (balance >= 0)
);

insert into Accounts(balance) values
(700.00),
(1400.00);

select *
from Accounts;

create table Transactions(
	transactionID int primary key auto_increment,
    fromAccountID int not null,
    toAccountID int not null,
    amount decimal(10,2),
    transactionDate datetime default current_timestamp,
    
    foreign key (fromAccountID) references Accounts(accountID),
    foreign key (toAccountID) references Accounts(accountID)
);

delimiter //
create procedure sp_transfer_money(in p_fromAccountID int,
									  p_toAccountID int,
                                      p_amount decimal(10,2))
begin
	declare current_balance decimal(10,2);
    
    start transaction;
    
    select balance into current_balance
    from Accounts
    where accountID = p_fromAccountID
    for update;
    
    if current_balance < p_amount then
		rollback;
        signal sqlstate '45000' set message_text
        = 'Lỗi Giao dịch: Số dư tài khoản nguồn không đủ.';
	else
		update Accounts
        set balance = balance - p_amount
        where accountID = p_fromAccountID;
        
        update Accounts
        set balance = balance + p_amount
        where accountID = p_toAccountID;
        
	    insert into Transactions (fromAccountID, toAccountID, amount)
        VALUES (p_fromAccountID, p_toAccountID, p_amount);
        
        commit;
	end if;
end //
delimiter ;

call sp_transfer_money(1,2,500.00);

select *
from Accounts;

call sp_transfer_money(2,1,2100.00);
