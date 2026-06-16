package com.android.budgetbuddy;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import android.util.SparseBooleanArray;


public class AdapterTahunan extends RecyclerView.Adapter<AdapterTahunan.ViewHolder> {
    private Context mContext;
    private List<YearlyTransaction> mYearlyTransactions;
    private HashSet<String> processedYears = new HashSet<>();
    private SparseBooleanArray itemVisibilityArray = new SparseBooleanArray();

    public AdapterTahunan(Context context, List<Transaction> transactions) {
        mContext = context;
        mYearlyTransactions = prepareYearlyTransactions(transactions);
    }

    private List<YearlyTransaction> prepareYearlyTransactions(List<Transaction> transactions) {
        List<YearlyTransaction> yearlyTransactions = new ArrayList<>();
        Collections.sort(transactions, new Comparator<Transaction>() {
            @Override
            public int compare(Transaction t1, Transaction t2) {
                SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy", Locale.getDefault());
                try {
                    Date date1 = sdf.parse(t1.getTanggal());
                    Date date2 = sdf.parse(t2.getTanggal());
                    return date1.compareTo(date2);
                } catch (ParseException e) {
                    e.printStackTrace();
                }
                return 0;
            }
        });

        String currentYear = "";
        double totalPemasukan = 0;
        double totalPengeluaran = 0;

        for (Transaction transaction : transactions) {
            String year = getYear(transaction.getTanggal());
            if (!currentYear.equals(year)) {
                if (!currentYear.isEmpty()) {
                    yearlyTransactions.add(new YearlyTransaction(currentYear, totalPemasukan, totalPengeluaran));
                }
                currentYear = year;
                totalPemasukan = 0;
                totalPengeluaran = 0;
            }

            if (transaction.getJenis().equals("Pemasukan")) {
                totalPemasukan += transaction.getNominal();
            } else if (transaction.getJenis().equals("Pengeluaran")) {
                totalPengeluaran += transaction.getNominal();
            }
        }

        if (!currentYear.isEmpty()) {
            yearlyTransactions.add(new YearlyTransaction(currentYear, totalPemasukan, totalPengeluaran));
        }

        return yearlyTransactions;
    }

    @NonNull
    @Override
    public ViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(mContext).inflate(R.layout.transaction_tahunan, parent, false);
        return new ViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ViewHolder holder, int position) {
        YearlyTransaction currentYearlyTransaction = mYearlyTransactions.get(position);

        holder.isiTahun.setText(currentYearlyTransaction.getTahun());
        holder.tpemasukan.setText(String.format(Locale.getDefault(), "Pemasukan: Rp %.2f", currentYearlyTransaction.getTotalPemasukan()));
        holder.tpengeluaran.setText(String.format(Locale.getDefault(), "Pengeluaran: Rp %.2f", currentYearlyTransaction.getTotalPengeluaran()));
    }

    @Override
    public int getItemCount() {
        return mYearlyTransactions.size();
    }

    public static class ViewHolder extends RecyclerView.ViewHolder {
        public TextView isiTahun;
        public TextView tpemasukan;
        public TextView tpengeluaran;

        public ViewHolder(@NonNull View itemView) {
            super(itemView);
            isiTahun = itemView.findViewById(R.id.isitahun);
            tpemasukan = itemView.findViewById(R.id.Tpemasukan);
            tpengeluaran = itemView.findViewById(R.id.Tpengeluaran);
        }
    }

    private String getYear(String dateString) {
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy", Locale.getDefault());
        try {
            Date date = sdf.parse(dateString);
            Calendar calendar = Calendar.getInstance();
            calendar.setTime(date);
            return String.valueOf(calendar.get(Calendar.YEAR));
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return "";
    }

    private class YearlyTransaction {
        private String tahun;
        private double totalPemasukan;
        private double totalPengeluaran;

        public YearlyTransaction(String tahun, double totalPemasukan, double totalPengeluaran) {
            this.tahun = tahun;
            this.totalPemasukan = totalPemasukan;
            this.totalPengeluaran = totalPengeluaran;
        }

        public String getTahun() {
            return tahun;
        }

        public double getTotalPemasukan() {
            return totalPemasukan;
        }

        public double getTotalPengeluaran() {
            return totalPengeluaran;
        }
    }
}
