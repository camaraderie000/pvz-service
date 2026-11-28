package com.example.pvz.metrics;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.Gauge;
import io.micrometer.core.instrument.MeterRegistry;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Component
public class BusinessMetrics {
    private final Counter pvz, receptions, products;

    public BusinessMetrics(MeterRegistry registry, JdbcClient jdbc) {
        pvz = Counter.builder("pvz.created").register(registry);
        receptions = Counter.builder("receptions.created").register(registry);
        products = Counter.builder("products.added").register(registry);
        Gauge.builder("pvz.open.receptions", () ->
                jdbc.sql("SELECT count(*) FROM receptions WHERE status = 'in_progress'")
                        .query(Long.class).single()).register(registry);
    }

    public void pvzCreated()       { afterCommit(pvz::increment); }
    public void receptionCreated() { afterCommit(receptions::increment); }
    public void productAdded()     { afterCommit(products::increment); }

    private static void afterCommit(Runnable action) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override public void afterCommit() { action.run(); }
            });
        } else {
            action.run();
        }
    }
}