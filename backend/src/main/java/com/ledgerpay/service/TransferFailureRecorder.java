package com.ledgerpay.service;

import com.ledgerpay.dto.request.TransferRequest;
import com.ledgerpay.entity.Transfer;
import com.ledgerpay.entity.Wallet;
import com.ledgerpay.repository.TransferRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class TransferFailureRecorder {

    private final TransferRepository transferRepository;

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void recordInsufficientFunds(Wallet sender, Wallet recipient, TransferRequest request) {
        transferRepository.save(Transfer.builder()
                .reference(UUID.randomUUID().toString())
                .senderWallet(sender)
                .recipientWallet(recipient)
                .amount(request.getAmount())
                .currency(sender.getCurrency())
                .description(request.getDescription())
                .status(Transfer.TransferStatus.FAILED)
                // Failed requests are audit records, not successful idempotency receipts.
                .idempotencyKey(null)
                .build());
    }
}
