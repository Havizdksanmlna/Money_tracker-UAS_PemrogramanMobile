import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/currency_provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        children: [
          // Appearance Section
          _buildSectionHeader(context, 'Tampilan'),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SwitchListTile(
                secondary: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text('Mode Gelap'),
                subtitle: Text(
                  themeProvider.isDarkMode ? 'Aktif' : 'Nonaktif',
                ),
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
              );
            },
          ),
          const Divider(),

          // Currency Section
          _buildSectionHeader(context, 'Mata Uang'),
          Consumer<CurrencyProvider>(
            builder: (context, currencyProvider, child) {
              return ListTile(
                leading: const Icon(Icons.currency_exchange),
                title: const Text('Kurs Mata Uang'),
                subtitle: currencyProvider.isLoading
                    ? const Text('Memuat...')
                    : Text('${currencyProvider.currencies.length} mata uang tersedia'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showCurrencyDialog(context);
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Perbarui Kurs'),
            subtitle: const Text('Ambil data kurs terbaru'),
            onTap: () {
              context.read<CurrencyProvider>().loadExchangeRates();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Memperbarui data kurs...')),
              );
            },
          ),
          const Divider(),

          // Data Section
          _buildSectionHeader(context, 'Data'),
          Consumer<TransactionProvider>(
            builder: (context, provider, child) {
              return ListTile(
                leading: const Icon(Icons.analytics),
                title: const Text('Statistik'),
                subtitle: Text('${provider.transactions.length} transaksi'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showStatisticsDialog(context);
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_sweep),
            title: const Text('Hapus Semua Data'),
            subtitle: const Text('Hapus semua transaksi'),
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: () {
              _showDeleteAllDialog(context);
            },
          ),
          const Divider(),

          // About Section
          _buildSectionHeader(context, 'Tentang'),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text('Versi Aplikasi'),
            subtitle: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('Pengembang'),
            subtitle: Text('Havizd Kisan Maulana'),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Lisensi'),
            subtitle: const Text('MIT License'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Money Tracker',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.account_balance_wallet, size: 48),
                children: [
                  const Text('Aplikasi manajemen keuangan pribadi yang membantu Anda melacak pemasukan dan pengeluaran.'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2,
    );

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kurs Mata Uang',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Base: IDR (Indonesian Rupiah)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Divider(),
              Consumer<CurrencyProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (provider.errorMessage != null) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        provider.errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  return SizedBox(
                    width: double.maxFinite,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: provider.currencies.length,
                      itemBuilder: (context, index) {
                        final currency = provider.currencies[index];
                        return ListTile(
                          title: Text('${currency.code} - ${currency.name}'),
                          trailing: Text(
                            currencyFormat.format(currency.rate),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatisticsDialog(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<TransactionProvider>(
            builder: (context, provider, child) {
              final stats = provider.statistics;
              final incomeCount = provider.incomeTransactions.length;
              final expenseCount = provider.expenseTransactions.length;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Statistik Keuangan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  _buildStatRow('Total Transaksi', '${provider.transactions.length}'),
                  _buildStatRow('Transaksi Pemasukan', '$incomeCount'),
                  _buildStatRow('Transaksi Pengeluaran', '$expenseCount'),
                  const Divider(),
                  _buildStatRow(
                    'Total Pemasukan',
                    currencyFormat.format(stats['income']),
                  ),
                  _buildStatRow(
                    'Total Pengeluaran',
                    currencyFormat.format(stats['expense']),
                  ),
                  _buildStatRow(
                    'Saldo',
                    currencyFormat.format(stats['balance']),
                    isBalance: true,
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {bool isBalance = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBalance ? FontWeight.bold : FontWeight.normal,
              fontSize: isBalance ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Data'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua transaksi? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              final provider = context.read<TransactionProvider>();
              final transactions = List.from(provider.transactions);

              for (var transaction in transactions) {
                await provider.deleteTransaction(transaction.id!);
              }

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Semua transaksi berhasil dihapus'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}