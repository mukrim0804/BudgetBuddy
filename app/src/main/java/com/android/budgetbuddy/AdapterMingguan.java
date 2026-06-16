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


public class AdapterMingguan extends RecyclerView.Adapter<AdapterMingguan.ViewHolder> {
    private Context mContext;
    private List<Transaction> mTransactions;
    private HashSet<String> processedWeeks = new HashSet<>();
    private SparseBooleanArray itemVisibilityArray = new SparseBooleanArray();

    public AdapterMingguan(Context context, List<Transaction> transactions) {
        mContext = context;
        mTransactions = transactions;
        sortTransactionsByMonth();
    }

    private void sortTransactionsByMonth() {
        Collections.sort(mTransactions, new Comparator<Transaction>() {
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
    }

    @NonNull
    @Override
    public ViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(mContext).inflate(R.layout.transaction_mingguan, parent, false);
        return new ViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ViewHolder holder, int position) {
        Transaction currentTransaction = mTransactions.get(position);
        String currentMonth = getMonth(currentTransaction.getTanggal());
        String currentWeek = getWeek(currentTransaction.getTanggal());

        if (!processedWeeks.contains(currentMonth + currentWeek)) {
            processedWeeks.add(currentMonth + currentWeek);
            holder.itemView.setVisibility(View.VISIBLE);

            holder.isiBulan.setText(currentMonth);
            holder.isiMinggu.setText(currentWeek);

            double totalPemasukan = 0;
            double totalPengeluaran = 0;
            for (Transaction transaction : mTransactions) {
                if (getMonth(transaction.getTanggal()).equals(currentMonth) && getWeek(transaction.getTanggal()).equals(currentWeek)) {
                    if (transaction.getJenis().equals("Pemasukan")) {
                        totalPemasukan += transaction.getNominal();
                    } else if (transaction.getJenis().equals("Pengeluaran")) {
                        totalPengeluaran += transaction.getNominal();
                    }
                }
            }
            holder.tpemasukan.setText(String.format(Locale.getDefault(), "Pemasukan: Rp %.2f", totalPemasukan));
            holder.tpengeluaran.setText(String.format(Locale.getDefault(), "Pengeluaran: Rp %.2f", totalPengeluaran));
        } else {
            holder.itemView.setVisibility(View.GONE);
            holder.itemView.setLayoutParams(new RecyclerView.LayoutParams(0, 0));
        }
    }

    @Override
    public int getItemCount() {
        return mTransactions.size(); // Or adjust this count based on unique weeks
    }

    public static class ViewHolder extends RecyclerView.ViewHolder {
        public TextView isiBulan;
        public TextView isiMinggu;
        public TextView tpemasukan;
        public TextView tpengeluaran;

        public ViewHolder(@NonNull View itemView) {
            super(itemView);
            isiBulan = itemView.findViewById(R.id.isibulan);
            isiMinggu = itemView.findViewById(R.id.isiminggu);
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

    private String getWeek(String dateString) {
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy", Locale.getDefault());
        try {
            Date date = sdf.parse(dateString);
            Calendar calendar = Calendar.getInstance();
            calendar.setTime(date);
            int dayOfMonth = calendar.get(Calendar.DAY_OF_MONTH);
            if (dayOfMonth <= 7) {
                return "Minggu ke 1";
            } else if (dayOfMonth <= 14) {
                return "Minggu ke 2";
            } else if (dayOfMonth <= 21) {
                return "Minggu ke 3";
            } else {
                return "Minggu ke 4";
            }
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return "";
    }
    @Override
    public void onViewRecycled(@NonNull ViewHolder holder) {
        super.onViewRecycled(holder);
        // Ketika item di-recycled, status visibilitasnya disimpan
        int position = holder.getAdapterPosition();
        if (position != RecyclerView.NO_POSITION) {
            itemVisibilityArray.put(position, holder.itemView.getVisibility() == View.VISIBLE);
        }
    }

    @Override
    public void onViewAttachedToWindow(@NonNull ViewHolder holder) {
        super.onViewAttachedToWindow(holder);
        // Ketika item di-attach ke window, status visibilitasnya diperiksa dan diatur kembali
        int position = holder.getAdapterPosition();
        if (position != RecyclerView.NO_POSITION) {
            boolean isVisible = itemVisibilityArray.get(position, true);
            holder.itemView.setVisibility(isVisible ? View.VISIBLE : View.GONE);
        }
    }
}
