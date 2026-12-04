import { useBackend, useSharedState } from '../backend';
import { AnimatedNumber, Box, Button, Divider, Flex, Icon, LabeledList, NoticeBox, ProgressBar, Section, Tabs } from '../components';
import { Window } from '../layouts';

const damageTypes = [
  {
    label: 'Травмы',
    type: 'bruteLoss',
    color: 'red',
  },
  {
    label: 'Ожоги',
    type: 'fireLoss',
    color: 'orange',
  },
  {
    label: 'Токсины',
    type: 'toxLoss',
    color: 'green',
  },
  {
    label: 'Гипоксия',
    type: 'oxyLoss',
    color: 'blue',
  },
];

const normalizeTools = (tools) => {
  if (!tools || !tools.length) {
    return [];
  }
  return tools.map((tool) => {
    if (typeof tool === 'string') {
      return { name: tool, icon: null };
    }
    return {
      name: tool?.name || 'Неизвестно',
      icon: tool?.icon || null,
    };
  });
};

const ToolPreview = (props) => {
  const tools = normalizeTools(props.tools);
  if (!tools.length) {
    return null;
  }
  return (
    <Flex wrap="wrap" align="center">
      {tools.map((tool, index) => (
        <Flex.Item key={`${tool.name}-${index}`} mr={1.5} mb={0.5}>
          <Flex align="center">
            {tool.icon ? (
              <Flex.Item mr={0.75}>
                <Box
                  style={{
                    width: '36px',
                    height: '36px',
                    background: 'rgba(0, 0, 0, 0.25)',
                    border: '1px solid rgba(255, 255, 255, 0.12)',
                    borderRadius: '3px',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}>
                  <Box
                    as="img"
                    src={`data:image/png;base64,${tool.icon}`}
                    style={{
                      width: '32px',
                      height: '32px',
                      imageRendering: 'pixelated',
                      msInterpolationMode: 'nearest-neighbor',
                    }} />
                </Box>
              </Flex.Item>
            ) : null}
            <Flex.Item>
              <Box>{tool.name}</Box>
            </Flex.Item>
          </Flex>
        </Flex.Item>
      ))}
    </Flex>
  );
};

export const OperatingComputer = (props) => {
  const [tab, setTab] = useSharedState('tab', 1);

  return (
    <Window
      width={430}
      height={560}
      resizable>
      <Window.Content overflow="auto">
        <Tabs>
          <Tabs.Tab
            selected={tab === 1}
            icon="heartbeat"
            onClick={() => setTab(1)}>
            Состояние пациента
          </Tabs.Tab>
          <Tabs.Tab
            selected={tab === 2}
            icon="procedures"
            onClick={() => setTab(2)}>
            Хирургические процедуры
          </Tabs.Tab>
        </Tabs>
        {tab === 1 && (
          <PatientStateView />
        )}
        {tab === 2 && (
          <SurgeryProceduresView />
        )}
      </Window.Content>
    </Window>
  );
};

const PatientStateView = (props) => {
  const { data } = useBackend();
  const {
    table,
    procedures = [],
    patient = null,
  } = data;

  if (!table) {
    return (
      <NoticeBox danger>
        <Icon name="exclamation-triangle" mr={1} />
        Хирургический стол не обнаружен
      </NoticeBox>
    );
  }

  if (!patient) {
    return (
      <NoticeBox info>
        <Icon name="user-slash" mr={1} />
        Пациент не обнаружен на операционном столе
      </NoticeBox>
    );
  }

  return (
    <>
      <Section
        title="Состояние пациента"
        buttons={(
          <Box inline bold color={patient.statstate}>
            {patient.stat}
          </Box>
        )}>
        <Flex align="flex-start">
          <Flex.Item mr={2}>
            <Box
              style={{
                width: '110px',
                height: '110px',
                background: 'rgba(0, 0, 0, 0.35)',
                border: '1px solid rgba(255, 255, 255, 0.15)',
                borderRadius: '4px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                overflow: 'hidden',
              }}>
              {patient.preview ? (
                <Box
                  as="img"
                  src={`data:image/png;base64,${patient.preview}`}
                  style={{
                    width: '100px',
                    height: '100px',
                    imageRendering: 'pixelated',
                    msInterpolationMode: 'nearest-neighbor',
                  }} />
              ) : (
                <Icon name="user" size={4} color="label" />
              )}
            </Box>
          </Flex.Item>
          <Flex.Item grow={1} basis={0}>
            <LabeledList>
              <LabeledList.Item label="Пациент">
                <Box bold>{patient.name || 'Неизвестно'}</Box>
              </LabeledList.Item>
              <LabeledList.Item label="Состояние" color={patient.statstate}>
                {patient.stat}
              </LabeledList.Item>
              <LabeledList.Item label="Группа крови">
                {patient.blood_type || 'Неизвестно'}
              </LabeledList.Item>
              <LabeledList.Item label="Здоровье">
                <ProgressBar
                  value={patient.health}
                  minValue={patient.minHealth}
                  maxValue={patient.maxHealth}
                  ranges={{
                    good: [50, Infinity],
                    average: [0, 50],
                    bad: [-Infinity, 0],
                  }}>
                  <AnimatedNumber value={patient.health} />
                </ProgressBar>
              </LabeledList.Item>
            </LabeledList>
          </Flex.Item>
        </Flex>
      </Section>

      <Section title="Повреждения">
        <LabeledList>
          {damageTypes.map(type => {
            const label = (patient.is_robotic_organism && type.label === 'Токсины')
              ? 'Коррозия'
              : type.label;
            return (
              <LabeledList.Item key={type.type} label={label}>
                <ProgressBar
                  value={patient[type.type] / (patient.maxHealth || 100)}
                  minValue={0}
                  maxValue={1}
                  color={type.color}>
                  <AnimatedNumber value={patient[type.type]} />
                </ProgressBar>
              </LabeledList.Item>
            );
          })}
        </LabeledList>
      </Section>

      {procedures.length === 0 ? (
        <Section>
          <Box color="label" textAlign="center">
            <Icon name="check-circle" color="good" mr={1} />
            Нет активных процедур
          </Box>
        </Section>
      ) : (
        procedures.map(procedure => (
          <Section
            key={procedure.name}
            title={procedure.name}
            level={2}>
            <LabeledList>
              <LabeledList.Item label="След. процедура">
                <Box bold>{procedure.next_step}</Box>
              </LabeledList.Item>
              {procedure.next_step_tools && procedure.next_step_tools.length > 0 && (
                <LabeledList.Item
                  label={`Инструмент${procedure.next_step_tools.length > 1 ? 'ы' : ''}`}
                  verticalAlign="middle">
                  <ToolPreview tools={procedure.next_step_tools} />
                </LabeledList.Item>
              )}
              {procedure.chems_needed && (
                <LabeledList.Item label="Необходимые химикаты">
                  {procedure.chems_needed}
                </LabeledList.Item>
              )}
              <LabeledList.Item label="Шанс успеха">
                <Box inline color={parseInt(procedure.next_step_chance, 10) >= 50 ? 'good' : 'average'}>
                  {procedure.next_step_chance}
                </Box>
              </LabeledList.Item>
              {procedure.alternative_step && (
                <>
                  <Divider />
                  <LabeledList.Item label="Альт. процедура">
                    <Box bold>{procedure.alternative_step}</Box>
                  </LabeledList.Item>
                  {procedure.alternative_step_tools && procedure.alternative_step_tools.length > 0 && (
                    <LabeledList.Item
                      label={`Инструмент${procedure.alternative_step_tools.length > 1 ? 'ы' : ''}`}
                      verticalAlign="middle">
                      <ToolPreview tools={procedure.alternative_step_tools} />
                    </LabeledList.Item>
                  )}
                  {procedure.alt_chems_needed && (
                    <LabeledList.Item label="Необходимые химикаты">
                      {procedure.alt_chems_needed}
                    </LabeledList.Item>
                  )}
                  <LabeledList.Item label="Шанс успеха">
                    <Box inline color={parseInt(procedure.alternative_step_chance, 10) >= 50 ? 'good' : 'average'}>
                      {procedure.alternative_step_chance}
                    </Box>
                  </LabeledList.Item>
                </>
              )}
            </LabeledList>
          </Section>
        ))
      )}

      {!!patient.special_condition && (
        <Section title="Особенности пациента">
          <Box preserveWhitespace color="label">
            {patient.special_condition}
          </Box>
        </Section>
      )}
    </>
  );
};

const SurgeryProceduresView = (props) => {
  const { act, data } = useBackend();
  const {
    surgeries_base = [],
    surgeries = [],
  } = data;

  return (
    <>
      <Section
        title="Продвинутые хирургические операции"
        buttons={(
          <Button
            icon="sync"
            content="Синхронизировать БД"
            onClick={() => act('sync')} />
        )}>
        {surgeries.length === 0 ? (
          <Box color="label" italic>
            Нет загруженных продвинутых операций.
          </Box>
        ) : (
          surgeries.map(surgery => (
            <Section
              title={surgery.name}
              key={surgery.name}
              level={2}>
              <Box color="label">{surgery.desc}</Box>
            </Section>
          ))
        )}
      </Section>

      <Section title="Базовые хирургические операции">
        {surgeries_base.map(surgery => (
          <Section
            title={surgery.name}
            key={surgery.name}
            level={2}>
            <Box color="label">{surgery.desc}</Box>
          </Section>
        ))}
      </Section>
    </>
  );
};
