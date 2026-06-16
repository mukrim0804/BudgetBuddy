package com.android.budgetbuddy;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.TextView;
import java.util.Collections;
import java.util.List;
import java.util.ArrayList;


import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import com.google.firebase.firestore.FirebaseFirestore;

import java.util.List;

public class TransactionAdapter extends RecyclerView.Adapter<TransactionAdapter.TransactionViewHolder> {

    private Context context;
    private List<Transaction> transactionList; // Displayed list
    private List<Transaction> fullTransactionList; // Full list for reference
    private FirebaseFirestore db;

    public TransactionAdapter(Context context, List<Transaction> transactionList) {
        this.context = context;
        this.transactionList = new ArrayList<>(transactionList);
        this.fullTransactionList = new ArrayList<>(transactionList);
        this.db = FirebaseFirestore.getInstance(); // Initialize Firestore
    }

    public void setTransactions(List<Transaction> transactions) {
        this.fullTransactionList.clear();
        this.fullTransactionList.addAll(transactions);
        applyFiltersAndSort(null, true); // Default sort by ascending
    }

    public void applyFiltersAndSort(String category, boolean ascending) {
        List<Transaction> filteredList = new ArrayList<>();

        // Filter
        if (category == null || category.equals("Semua")) {
            filteredList.addAll(fullTransactionList);
        } else {
            for (Transaction transaction : fullTransactionList) {
                if (transaction.getKategori().equals(category)) {
                    filteredList.add(transaction);
                }
            }
        }

        // Sort
        if (ascending) {
            Collections.sort(filteredList, (t1, t2) -> Double.compare(t1.getNominal(), t2.getNominal()));
        } else {
            Collections.sort(filteredList, (t1, t2) -> Double.compare(t2.getNominal(), t1.getNominal()));
        }

        transactionList.clear();
        transactionList.addAll(filteredList);
        notifyDataSetChanged();
        ((Home) context).updateCategoryTotals(filteredList);
    }

    @NonNull
    @Override
    public TransactionViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(context).inflate(R.layout.transaction_item, parent, false);
        return new TransactionViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull TransactionViewHolder holder, int position) {
        Transaction transaction = transactionList.get(position);

        holder.textViewJenis.setText(transaction.getJenis());
        holder.textViewNominal.setText("Rp " + transaction.getNominal());
        holder.textViewTanggal.setText(transaction.getTanggal());
        holder.textViewKategori.setText(transaction.getKategori());
        holder.textViewCatatan.setText(transaction.getCatatan());

        holder.buttonDelete.setOnClickListener(v -> {
            db.collection("transaksi").document(transaction.getId())
                    .delete()
                    .addOnSuccessListener(aVoid -> {
                        transactionList.remove(position);
                        notifyItemRemoved(position);
                        notifyItemRangeChanged(position, transactionList.size());
                    })
                    .addOnFailureListener(e -> {
                        // Handle failure
                    });
        });
    }

    @Override
    public int getItemCount() {
        return transactionList.size();
    }

    public static class TransactionViewHolder extends RecyclerView.ViewHolder {
        TextView textViewJenis, textViewNominal, textViewTanggal, textViewKategori, textViewCatatan;
        Button buttonDelete;

        public TransactionViewHolder(@NonNull View itemView) {
            super(itemView);

            textViewJenis = itemView.findViewById(R.id.isiJenis);
            textViewNominal = itemView.findViewById(R.id.isiNominal);
            textViewTanggal = itemView.findViewById(R.id.isiTanggal);
            textViewKategori = itemView.findViewById(R.id.isiKategori);
            textViewCatatan = itemView.findViewById(R.id.isiCatatan);
            buttonDelete = itemView.findViewById(R.id.delete);
        }
    }
}

