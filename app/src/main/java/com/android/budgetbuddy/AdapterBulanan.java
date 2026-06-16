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
import java.util.List;
import java.util.Locale;
import android.util.SparseBooleanArray;

public class AdapterBulanan extends RecyclerView.Adapter<AdapterBulanan.ViewHolder> {
    private Context mContext;
    private List<MonthlyTransaction> mMonthlyTransactions;
    private SparseBooleanArray itemVisibilityArray = new SparseBooleanArray();

    public AdapterBulanan(Context context, List<Transaction> transactions) {
        mContext = context;
        mMonthlyTransactions = prepareMonthlyTransactions(transactions);
    }

    private List<MonthlyTransaction> prepareMonthlyTransactions(List<Transaction> transactions) {
        List<MonthlyTransaction> monthlyTransactions = new ArrayList<>();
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

        String currentMonth = "";
        String currentYear = "";
        double totalPemasukan = 0;
        double totalPengeluaran = 0;

        for (Transaction transaction : transactions) {
            String month = getMonth(transaction.getTanggal());
            String year = getYear(transaction.getTanggal());
            if (!currentMonth.equals(month) || !currentYear.equals(year)) {
                if (!currentMonth.isEmpty()) {
                    monthlyTransactions.add(new MonthlyTransaction(currentMonth, currentYear, totalPemasukan, totalPengeluaran));
                }
                currentMonth = month;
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

        if (!currentMonth.isEmpty()) {
            monthlyTransactions.add(new MonthlyTransaction(currentMonth, currentYear, totalPemasukan, totalPengeluaran));
        }

        return monthlyTransactions;
    }

    @NonNull
    @Override
    public ViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(mContext).inflate(R.layout.transaction_bulanan, parent, false);
        return new ViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ViewHolder holder, int position) {
        MonthlyTransaction currentMonthlyTransaction = mMonthlyTransactions.get(position);

        holder.isiTahun.setText(currentMonthlyTransaction.getTahun());
        holder.isiBulan.setText(currentMonthlyTransaction.getBulan());
        holder.tpemasukan.setText(String.format(Locale.getDefault(), "Pemasukan: Rp %.2f", currentMonthlyTransaction.getTotalPemasukan()));
        holder.tpengeluaran.setText(String.format(Locale.getDefault(), "Pengeluaran: Rp %.2f", currentMonthlyTransaction.getTotalPengeluaran()));
    }

    @Override
    public int getItemCount() {
        return mMonthlyTransactions.size();
    }

    public static class ViewHolder extends RecyclerView.ViewHolder {
        public TextView isiTahun;
        public TextView isiBulan;
        public TextView tpemasukan;
        public TextView tpengeluaran;

        public ViewHolder(@NonNull View itemView) {
            super(itemView);
            isiTahun = itemView.findViewById(R.id.isitahun);
            isiBulan = itemView.findViewById(R.id.isibulan);
            tpemasukan = itemView.findViewById(R.id.Tpemasukan);
            tpengeluaran = itemView.findViewById(R.id.Tpengeluaran);
        }
    }

    private String getMonth(String dateString) {
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy", Locale.getDefault());
        try {
            Date date = sdf.parse(dateString);
            Calendar calendar = Calendar.getInstance();
            calendar.setTime(date);
            int month = calendar.get(Calendar.MONTH);
            String[] monthNames = new String[]{"Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"};
            return monthNames[month];
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return "";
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

    private class MonthlyTransaction {
        private String bulan;
        private String tahun;
        private double totalPemasukan;
        private double totalPengeluaran;

        public MonthlyTransaction(String bulan, String tahun, double totalPemasukan, double totalPengeluaran) {
            this.bulan = bulan;
            this.tahun = tahun;
            this.totalPemasukan = totalPemasukan;
            this.totalPengeluaran = totalPengeluaran;
        }

        public String getBulan() {
            return bulan;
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
