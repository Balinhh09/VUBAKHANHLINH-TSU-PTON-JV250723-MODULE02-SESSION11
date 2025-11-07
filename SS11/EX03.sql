create table TransactionHistory(
	historyID int primary key auto_increment,
    transactionID int not null,
    accountID int not null,
    amount decimal(10,2),
    transactionDate datetime,
    type varchar(50),
    
    foreign key (transactionID) references transactions(transactionID),
    foreign key (accountID) references accounts(accountID)
);

delimiter //
create trigger after_insert_transaction
after insert on Transactions
for each row
begin 
	insert into TransactionHistory (
		transactionID,
        accountID,
        amount,
        transactionDate,
        type
	) values (
		new.transactionID,
        new.fromAccountID,
        -new.amount,
        new.transactionDate,
        'Debit'
	);
    
    insert into TransactionHistory (
		transactionID,
        accountID,
        amount,
        transactionDate,
        type
	) values (
		new.transactionID,
        new.fromAccountID,
        new.amount,
        new.transactionDate,
        'Credit'
	);
end //
delimiter ;

call sp_transfer_money(1,2,100.00);

select *
from TransactionHistory;