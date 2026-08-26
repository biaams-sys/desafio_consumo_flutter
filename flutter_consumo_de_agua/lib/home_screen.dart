import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'registro_agua.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<RegistroAgua> _registros = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString('agua_data');

    if (dataString != null) {
      final List<dynamic> decoded = jsonDecode(dataString);
      setState(() {
        _registros = decoded.map((item) => RegistroAgua.fromMap(item)).toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_registros.map((e) => e.toMap()).toList());
    await prefs.setString('agua_data', encoded);
  }

  double get _totalConsumidoMl => _registros.fold(0, (sum, item) => sum + item.quantidadeMl);

  double get _metaAtualMl => _registros.isNotEmpty ? _registros.last.metaDiariaMl : 2450.0;

  double get _porcentagemTotalMeta {
    if (_metaAtualMl == 0) return 0;
    return (_totalConsumidoMl / _metaAtualMl) * 100;
  }

  void _adicionarOuEditarRegistro({RegistroAgua? registroExistente}) {
    _exibirFormularioModal(
      context: context,
      registro: registroExistente,
      onSave: (data, quantidade, peso) {
        setState(() {
          if (registroExistente == null) {
            _registros.add(RegistroAgua(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              data: data,
              quantidadeMl: quantidade,
              pesoKg: peso,
            ));
          } else {
            registroExistente.data = data;
            registroExistente.quantidadeMl = quantidade;
            registroExistente.pesoKg = peso;
          }
        });
        _salvarDados();
      },
    );
  }

  void _removerRegistro(String id) {
    setState(() {
      _registros.removeWhere((item) => item.id == id);
    });
    _salvarDados();
  }

  void _exibirFormularioModal({
    required BuildContext context,
    RegistroAgua? registro,
    required Function(String data, double quantidade, double peso) onSave,
  }) {
    final dataCtrl = TextEditingController(
      text: registro?.data ?? '${DateTime.now().day.toString().padLeft(2, '0')}/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}',
    );
    final quantidadeCtrl = TextEditingController(text: registro?.quantidadeMl.toString() ?? '250');
    final pesoCtrl = TextEditingController(text: registro?.pesoKg.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            top: 16,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    registro == null ? 'Registrar Água' : 'Editar Registro',
                    style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: dataCtrl,
                    decoration: InputDecoration(
                      labelText: 'Data / Horário',
                      prefixIcon: const Icon(Icons.calendar_today_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      filled: true,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Informe a data' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: quantidadeCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Quantidade (ml)',
                            prefixIcon: const Icon(Icons.local_drink_rounded),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            filled: true,
                          ),
                          validator: (v) => double.tryParse(v ?? '') == null ? 'Inválido' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: pesoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Peso Atual (kg)',
                            prefixIcon: const Icon(Icons.monitor_weight_outlined),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            filled: true,
                          ),
                          validator: (v) => double.tryParse(v ?? '') == null ? 'Inválido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          onSave(
                            dataCtrl.text,
                            double.parse(quantidadeCtrl.text),
                            double.parse(pesoCtrl.text),
                          );
                          Navigator.of(ctx).pop();
                        }
                      },
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        registro == null ? 'Salvar Registro' : 'Atualizar Registro',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bebi Água',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _adicionarOuEditarRegistro(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Registrar'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Consumo Diário',
                                style: TextStyle(
                                  color: colorScheme.onPrimaryContainer.withAlpha(180),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_totalConsumidoMl.toStringAsFixed(0)} / ${_metaAtualMl.toStringAsFixed(0)} ml',
                                style: TextStyle(
                                  color: colorScheme.onPrimaryContainer,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_porcentagemTotalMeta.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (_porcentagemTotalMeta / 100).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: colorScheme.onPrimaryContainer.withAlpha(40),
                          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _registros.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.water_drop_outlined,
                                size: 64,
                                color: colorScheme.outline.withAlpha(120),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Nenhum registro de água.',
                                style: TextStyle(
                                  color: colorScheme.outline,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: _registros.length,
                          itemBuilder: (context, index) {
                            final item = _registros[index];
                            return Container(
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: colorScheme.outlineVariant.withAlpha(80),
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _adicionarOuEditarRegistro(registroExistente: item),
                                child: Padding(
                                  padding: const EdgeInsets.all(14.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          CircleAvatar(
                                            radius: 18,
                                            backgroundColor: colorScheme.secondaryContainer,
                                            child: Icon(
                                              Icons.water_drop_rounded,
                                              color: colorScheme.onSecondaryContainer,
                                              size: 18,
                                            ),
                                          ),
                                          IconButton(
                                            constraints: const BoxConstraints(),
                                            padding: EdgeInsets.zero,
                                            icon: const Icon(Icons.close_rounded, size: 20),
                                            color: colorScheme.error,
                                            onPressed: () => _removerRegistro(item.id),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${item.quantidadeMl.toStringAsFixed(0)} ml',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.data,
                                            style: TextStyle(
                                              color: colorScheme.onSurfaceVariant,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: colorScheme.tertiaryContainer,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '${item.pesoKg} kg | ${item.porcentagemMeta.toStringAsFixed(0)}%',
                                          style: TextStyle(
                                            color: colorScheme.onTertiaryContainer,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}