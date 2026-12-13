<div align="center">

<h1>hazard3</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-verilog-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Luke Wren's Hazard3, the three-stage RV32 core in the RP2350, taken as a black box.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>pmpRegions</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 16]</code></small></td><td align="center" valign="middle"><small>Parameter pmpRegions</small></td></tr>
<tr><td align="center" valign="middle"><small><code>breakpointTriggers</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 4]</code></small></td><td align="center" valign="middle"><small>Parameter breakpointTriggers</small></td></tr>
<tr><td align="center" valign="middle"><small><code>numIrqs</code></small></td><td align="center" valign="middle"><small><code>1</code></small></td><td align="center" valign="middle"><small><code>[1, 32]</code></small></td><td align="center" valign="middle"><small>Parameter numIrqs</small></td></tr>
<tr><td align="center" valign="middle"><small><code>irqPriorityBits</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 4]</code></small></td><td align="center" valign="middle"><small>Parameter irqPriorityBits</small></td></tr>
<tr><td align="center" valign="middle"><small><code>muldivUnroll</code></small></td><td align="center" valign="middle"><small><code>1</code></small></td><td align="center" valign="middle"><small><code>[1, 2, 4, 8]</code></small></td><td align="center" valign="middle"><small>Parameter muldivUnroll</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionA</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionA</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionC</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionC</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionE</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionE</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionM</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionM</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZba</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZba</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZbb</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZbb</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZbc</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZbc</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZbkb</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZbkb</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZbkx</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZbkx</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZbs</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZbs</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZcb</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（407）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZcmp</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（429）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionZifencei</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionZifencei</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionXh3irq</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionXh3irq</small></td></tr>
<tr><td align="center" valign="middle"><small><code>extensionXh3power</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle extensionXh3power</small></td></tr>
<tr><td align="center" valign="middle"><small><code>csrMMandatory</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle csrMMandatory</small></td></tr>
<tr><td align="center" valign="middle"><small><code>csrMTrap</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle csrMTrap</small></td></tr>
<tr><td align="center" valign="middle"><small><code>csrCounter</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle csrCounter</small></td></tr>
<tr><td align="center" valign="middle"><small><code>uMode</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（529）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>debugSupport</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（630）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>mulFast</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle mulFast</small></td></tr>
<tr><td align="center" valign="middle"><small><code>mulFaster</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（749）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>mulhFast</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（758）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>fastBranchcmp</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle fastBranchcmp</small></td></tr>
<tr><td align="center" valign="middle"><small><code>branchPredictor</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>（789）</small></td></tr>
<tr><td align="center" valign="middle"><small><code>resetRegfile</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle resetRegfile</small></td></tr>
</table>
</div>

<hr>

<h3>Usage</h3>

```console
$ ran lint hazard3
$ ran test hazard3
$ ran export hazard3 -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
