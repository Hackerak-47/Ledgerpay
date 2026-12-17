package com.ledgerpay.service;

import com.ledgerpay.dto.request.TransferRequest;
import com.ledgerpay.entity.Transfer;
import com.ledgerpay.entity.User;
import com.ledgerpay.entity.Wallet;
import com.ledgerpay.repository.TransferRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.Mockito.verify;

@ExtendWith(MockitoExtension.class)
class TransferFailureRecorderTest {

    @Mock private TransferRepository transferRepository;
    @InjectMocks private TransferFailureRecorder recorder;

    @Test
    void insufficientFundsAttemptIsPersistedWithoutLedgerOrIdempotencyReceipt() {
        Wallet sender = wallet(1L, "aarav@ledgerpay.in");
        Wallet recipient = wallet(2L, "priya@ledgerpay.in");
        TransferRequest request = new TransferRequest();
        request.setRecipientEmail("priya@ledgerpay.in");
        request.setAmount(new BigDecimal("250.0000"));
        request.setDescription("Rent");

        recorder.recordInsufficientFunds(sender, recipient, request);

        ArgumentCaptor<Transfer> captor = ArgumentCaptor.forClass(Transfer.class);
        verify(transferRepository).save(captor.capture());
        Transfer failed = captor.getValue();
        assertEquals(Transfer.TransferStatus.FAILED, failed.getStatus());
        assertEquals(sender, failed.getSenderWallet());
        assertEquals(recipient, failed.getRecipientWallet());
        assertEquals(new BigDecimal("250.0000"), failed.getAmount());
        assertNull(failed.getIdempotencyKey());
        assertEquals(0, failed.getLedgerEntries().size());
    }

    private Wallet wallet(Long id, String email) {
        User user = User.builder().id(id).email(email).name(email).build();
        return Wallet.builder()
                .id(id)
                .user(user)
                .currency("INR")
                .balance(new BigDecimal("100.0000"))
                .status(Wallet.WalletStatus.ACTIVE)
                .build();
    }
}
