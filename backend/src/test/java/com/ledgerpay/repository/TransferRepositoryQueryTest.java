package com.ledgerpay.repository;

import com.ledgerpay.entity.Transfer;
import com.ledgerpay.entity.User;
import com.ledgerpay.entity.Wallet;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

import static org.junit.jupiter.api.Assertions.assertEquals;

@DataJpaTest
@ActiveProfiles("local")
class TransferRepositoryQueryTest {

    @Autowired private UserRepository userRepository;
    @Autowired private WalletRepository walletRepository;
    @Autowired private TransferRepository transferRepository;

    private Wallet aarav;
    private Wallet priya;
    private Wallet rohan;

    @BeforeEach
    void setUp() {
        aarav = createWallet("Aarav Sharma", "aarav@ledgerpay.in");
        priya = createWallet("Priya Patel", "priya@ledgerpay.in");
        rohan = createWallet("Rohan Verma", "rohan@ledgerpay.in");
        createTransfer(aarav, priya, "Rent payment");
        createTransfer(priya, aarav, "Refund");
        createTransfer(rohan, aarav, "Refund");
        transferRepository.flush();
    }

    @Test
    void walletTransactionQueryFiltersCounterpartyAndDirectionBeforePaging() {
        Page<Transfer> incomingFromRohan = transferRepository.findWalletTransactions(
                aarav.getId(), "Rohan", Transfer.TransferStatus.COMPLETED,
                "INCOMING", PageRequest.of(0, 1));
        Page<Transfer> outgoingToPriya = transferRepository.findWalletTransactions(
                aarav.getId(), "priya@ledgerpay.in", null,
                "OUTGOING", PageRequest.of(0, 1));

        assertEquals(1, incomingFromRohan.getTotalElements());
        assertEquals("Rohan Verma", incomingFromRohan.getContent().get(0)
                .getSenderWallet().getUser().getName());
        assertEquals(1, outgoingToPriya.getTotalElements());
        assertEquals("Priya Patel", outgoingToPriya.getContent().get(0)
                .getRecipientWallet().getUser().getName());
    }

    private Wallet createWallet(String name, String email) {
        User user = userRepository.save(User.builder()
                .name(name)
                .email(email)
                .passwordHash("test-hash")
                .build());
        return walletRepository.save(Wallet.builder()
                .user(user)
                .currency("INR")
                .balance(new BigDecimal("1000.0000"))
                .status(Wallet.WalletStatus.ACTIVE)
                .build());
    }

    private void createTransfer(Wallet sender, Wallet recipient, String description) {
        transferRepository.save(Transfer.builder()
                .reference(java.util.UUID.randomUUID().toString())
                .senderWallet(sender)
                .recipientWallet(recipient)
                .amount(new BigDecimal("10.0000"))
                .currency("INR")
                .description(description)
                .status(Transfer.TransferStatus.COMPLETED)
                .createdAt(OffsetDateTime.now())
                .build());
    }
}
