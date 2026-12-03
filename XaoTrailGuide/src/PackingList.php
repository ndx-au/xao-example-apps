<?php

declare(strict_types=1);

namespace XaoTrailGuide;

use DOMNode;
use Xao\DomDoc;

final class PackingList
{
    private array $items = [];

    public function collectGear(DOMNode $gear): void
    {
        $id = $gear->getAttribute('id');
        $stop = $gear->getAttribute('stop');
        $this->items[$id]['label'] = $gear->getAttribute('label');
        $this->items[$id]['stops'][$stop] = true;
        $gear->setAttribute('checklist-ref', 'pack-' . $id);
    }

    public function markDarkStop(DOMNode $stop): void
    {
        $stop->setAttribute('light-required', 'yes');
    }

    public function appendTo(DomDoc $doc): void
    {
        $list = $doc->ndAppendToRoot('packing-list');
        foreach ($this->items as $id => $entry) {
            $item = $doc->ndAppendToNode($list, 'item', null, ['id' => 'pack-' . $id, 'label' => $entry['label']]);
            foreach (array_keys($entry['stops']) as $stop) {
                $doc->ndAppendToNode($item, 'use', null, ['stop' => $stop]);
            }
        }
    }
}
