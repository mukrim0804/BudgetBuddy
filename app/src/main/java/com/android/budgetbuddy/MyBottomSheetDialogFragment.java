package com.android.budgetbuddy;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.Button;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.google.android.material.bottomsheet.BottomSheetDialogFragment;

public class MyBottomSheetDialogFragment extends BottomSheetDialogFragment {
    private Button applyButton;

    private RadioGroup sortRadioGroup;
    private RadioGroup filterRadioGroup;

    @Nullable
    @Override
    public View onCreateView(@NonNull LayoutInflater inflater, @Nullable ViewGroup container, @Nullable Bundle savedInstanceState) {
        View view = inflater.inflate(R.layout.bottom_sheet_layout, container, false);

        sortRadioGroup = view.findViewById(R.id.sortGroup);
        filterRadioGroup = view.findViewById(R.id.filterGroup);
        applyButton = view.findViewById(R.id.apply);
        applyButton.setOnClickListener(v -> applyFiltersAndDismiss());
        initializeRadioGroups();

        return view;
    }

    private void initializeRadioGroups() {
        setupRadioGroup(sortRadioGroup);
        setupRadioGroup(filterRadioGroup);
    }

    private void applyFiltersAndDismiss() {
        int sortId = sortRadioGroup.getCheckedRadioButtonId();
        int filterId = filterRadioGroup.getCheckedRadioButtonId();

        boolean ascending = sortId == R.id.rbTerkecil;
        String category = "Semua"; // Default to all
        if (filterId == R.id.rbKonsumsi) category = "Konsumsi";
        else if (filterId == R.id.rbTransportasi) category = "Transportasi";
        else if (filterId == R.id.rbGaji) category = "Gaji";
        else if (filterId == R.id.rbTabungan) category = "Tabungan";
        else if (filterId == R.id.rbKesehatan) category = "Kesehatan";
        else if (filterId == R.id.rbLain) category = "Lain-lain";

        // Get the adapter using the new method
        TransactionAdapter adapter = ((Home) getActivity()).getTransactionAdapter();
        adapter.applyFiltersAndSort(category, ascending);

        dismiss();  // Dismiss the bottom sheet dialog
    }

    private void setupRadioGroup(final RadioGroup radioGroup) {
        radioGroup.clearCheck();  // Clear any previous selections

        radioGroup.setOnCheckedChangeListener(new RadioGroup.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(RadioGroup group, int checkedId) {
                // This listener is not needed for specific actions, can be removed if performActionBasedOnSelection is not used elsewhere
            }
        });
    }
}
